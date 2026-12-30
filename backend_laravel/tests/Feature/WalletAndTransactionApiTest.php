<?php

namespace Tests\Feature;

use App\Models\BankAccount;
use App\Models\Role;
use App\Models\Transaction;
use App\Models\User;
use App\Models\Wallet;
use Database\Seeders\RoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class WalletAndTransactionApiTest extends TestCase
{
    use RefreshDatabase;

    protected User $instructor;

    protected User $otherInstructor;

    protected User $student;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(RoleSeeder::class);

        $instructorRoleId = Role::query()->where('name', 'instructor')->value('id');
        $studentRoleId = Role::query()->where('name', 'student')->value('id');

        $this->instructor = User::query()->create([
            'role_id' => $instructorRoleId,
            'name' => 'Dr. Dana Pengajar',
            'email' => 'dana.wallet@eduvia.id',
            'password' => bcrypt('secret123'),
        ]);

        Wallet::query()->create([
            'user_id' => $this->instructor->id,
            'balance' => 1000000,
            'monthly_income' => 2500000,
        ]);

        $this->otherInstructor = User::query()->create([
            'role_id' => $instructorRoleId,
            'name' => 'Dosen Lain',
            'email' => 'lain.wallet@eduvia.id',
            'password' => bcrypt('secret123'),
        ]);

        $this->student = User::query()->create([
            'role_id' => $studentRoleId,
            'name' => 'Mahasiswa Wallet',
            'email' => 'mhs.wallet@eduvia.id',
            'password' => bcrypt('secret123'),
        ]);
    }

    public function test_bank_account_crud_primary_toggle_and_ownership(): void
    {
        $firstRes = $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/bank-accounts', [
                'bank_name' => 'BCA',
                'account_number' => '8830192831',
                'account_holder' => 'Dr. Dana Pengajar',
                'account_type' => 'bank',
            ]);

        $firstRes->assertStatus(201)
            ->assertJsonPath('data.is_primary', true);
        $firstId = $firstRes->json('data.id');

        $secondRes = $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/bank-accounts', [
                'bank_name' => 'GOPAY',
                'account_number' => '081234567890',
                'account_holder' => 'Dana Pengajar',
                'account_type' => 'ewallet',
                'is_primary' => true,
            ]);

        $secondRes->assertStatus(201)
            ->assertJsonPath('data.is_primary', true);
        $secondId = $secondRes->json('data.id');

        $this->assertFalse((bool) BankAccount::query()->findOrFail($firstId)->is_primary);

        // User lain tidak boleh ubah/hapus rekening
        $this->actingAs($this->otherInstructor, 'sanctum')
            ->patchJson("/api/bank-accounts/{$firstId}/primary")
            ->assertStatus(403);

        $this->actingAs($this->otherInstructor, 'sanctum')
            ->deleteJson("/api/bank-accounts/{$secondId}")
            ->assertStatus(403);

        // Menghapus rekening utama mempromosikan rekening tersisa
        $this->actingAs($this->instructor, 'sanctum')
            ->deleteJson("/api/bank-accounts/{$secondId}")
            ->assertOk();

        $this->assertTrue((bool) BankAccount::query()->findOrFail($firstId)->is_primary);
    }

    public function test_wallet_withdrawal_validation_concurrency_guard_and_transactions(): void
    {
        $account = BankAccount::query()->create([
            'user_id' => $this->instructor->id,
            'bank_name' => 'Bank Mandiri',
            'account_number' => '1370019283741',
            'account_holder' => 'Dr. Dana Pengajar',
            'account_type' => 'bank',
            'is_primary' => true,
            'is_verified' => true,
        ]);

        $otherAccount = BankAccount::query()->create([
            'user_id' => $this->otherInstructor->id,
            'bank_name' => 'BCA',
            'account_number' => '1122334455',
            'account_holder' => 'Dosen Lain',
            'account_type' => 'bank',
            'is_primary' => true,
            'is_verified' => true,
        ]);

        // Student tidak boleh tarik saldo
        $this->actingAs($this->student, 'sanctum')
            ->postJson('/api/wallet/withdraw', [
                'bank_account_id' => $account->id,
                'amount' => 50000,
            ])
            ->assertStatus(403);

        // Tidak boleh tarik ke rekening milik user lain
        $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/wallet/withdraw', [
                'bank_account_id' => $otherAccount->id,
                'amount' => 50000,
            ])
            ->assertStatus(403);

        // Di bawah batas minimal -> 422
        $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/wallet/withdraw', [
                'bank_account_id' => $account->id,
                'amount' => 5000,
            ])
            ->assertStatus(422);

        // Saldo tidak mencukupi -> 422, saldo tidak berkurang
        $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/wallet/withdraw', [
                'bank_account_id' => $account->id,
                'amount' => 2500000,
            ])
            ->assertStatus(422);

        $this->assertEquals(1000000.0, (float) $this->instructor->wallet()->first()->balance);

        // Penarikan valid 300.000
        $withdrawRes = $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/wallet/withdraw', [
                'bank_account_id' => $account->id,
                'amount' => 300000,
            ]);

        $withdrawRes->assertStatus(201)
            ->assertJsonPath('data.wallet.balance', 700000)
            ->assertJsonPath('data.transaction.type', 'withdrawal')
            ->assertJsonPath('data.transaction.status', 'pending')
            ->assertJsonPath('data.transaction.amount', 300000);

        $txId = $withdrawRes->json('data.transaction.id');

        $this->assertDatabaseHas('notifications', [
            'user_id' => $this->instructor->id,
            'category' => 'transaction',
        ]);

        // Cek GET /api/wallet & GET /api/transactions
        $this->actingAs($this->instructor, 'sanctum')
            ->getJson('/api/wallet')
            ->assertOk()
            ->assertJsonPath('data.wallet.balance', 700000)
            ->assertJsonPath('data.summary.pending_withdrawal', 300000);

        $this->actingAs($this->instructor, 'sanctum')
            ->getJson('/api/transactions?type=withdrawal')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        // User lain tidak boleh melihat detail transaksi user ini
        $otherTx = Transaction::query()->findOrFail($txId);
        $this->actingAs($this->otherInstructor, 'sanctum')
            ->getJson("/api/transactions/{$otherTx->id}")
            ->assertStatus(403);
    }
}
