<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\WithdrawWalletRequest;
use App\Http\Resources\BankAccountResource;
use App\Http\Resources\TransactionResource;
use App\Http\Resources\WalletResource;
use App\Models\BankAccount;
use App\Models\Transaction;
use App\Models\Wallet;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class WalletController extends Controller
{
    use ApiResponses;

    public function show(Request $request): JsonResponse
    {
        $user = $request->user();

        $wallet = Wallet::query()->firstOrCreate(
            ['user_id' => $user->id],
            ['balance' => 0, 'monthly_income' => 0]
        );

        $bankAccounts = $user->bankAccounts()
            ->orderByDesc('is_primary')
            ->orderByDesc('id')
            ->get();

        $totalIncome = (float) $user->transactions()
            ->whereIn('type', ['instructor_income', 'course_purchase'])
            ->whereIn('status', ['paid', 'success'])
            ->sum('amount');

        $totalWithdrawn = (float) $user->transactions()
            ->where('type', 'withdrawal')
            ->whereIn('status', ['paid', 'success'])
            ->sum('amount');

        $pendingWithdrawal = (float) $user->transactions()
            ->where('type', 'withdrawal')
            ->where('status', 'pending')
            ->sum('amount');

        return $this->successResponse([
            'wallet' => new WalletResource($wallet),
            'summary' => [
                'total_income' => $totalIncome,
                'total_withdrawn' => $totalWithdrawn,
                'pending_withdrawal' => $pendingWithdrawal,
            ],
            'bank_accounts' => BankAccountResource::collection($bankAccounts),
        ], 'Informasi dompet dan saldo berhasil diambil.');
    }

    public function withdraw(WithdrawWalletRequest $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();
        $amount = round((float) $validated['amount'], 2);

        $bankAccount = BankAccount::query()->findOrFail($validated['bank_account_id']);
        if (! $this->isOwnerOrAdmin($user, $bankAccount->user_id)) {
            return $this->errorResponse('Rekening tujuan bukan milik akun Anda.', 403);
        }

        $outcome = DB::transaction(function () use ($user, $bankAccount, $amount, $validated) {
            $wallet = Wallet::query()
                ->where('user_id', $user->id)
                ->lockForUpdate()
                ->first();

            if (! $wallet) {
                $wallet = Wallet::query()->create([
                    'user_id' => $user->id,
                    'balance' => 0,
                    'monthly_income' => 0,
                ]);
            }

            if ((float) $wallet->balance < $amount) {
                return null;
            }

            $wallet->decrement('balance', $amount);

            $orderCode = sprintf(
                'EDV-WD-%s-%s',
                now()->format('YmdHis'),
                strtoupper(Str::random(4))
            );

            $transaction = Transaction::query()->create([
                'user_id' => $user->id,
                'bank_account_id' => $bankAccount->id,
                'order_code' => $orderCode,
                'type' => 'withdrawal',
                'amount' => $amount,
                'status' => 'pending',
                'description' => $validated['description']
                    ?? "Penarikan Dana ke {$bankAccount->bank_name} ({$bankAccount->account_number})",
            ]);

            $transaction->load(['bankAccount']);

            return [
                'wallet' => $wallet->fresh(),
                'transaction' => $transaction,
            ];
        });

        if ($outcome === null) {
            return $this->errorResponse(
                'Saldo dompet tidak mencukupi untuk nominal penarikan ini.',
                422,
                ['amount' => ['Nominal penarikan melebihi saldo dompet yang tersedia.']]
            );
        }

        $formattedAmount = number_format($amount, 0, ',', '.');
        $this->safeNotifyUser(
            $user,
            'Permintaan Penarikan Dana',
            "Pengajuan penarikan Rp {$formattedAmount} ke {$bankAccount->bank_name} sedang diproses.",
            'transaction',
            [
                'transaction_id' => $outcome['transaction']->id,
                'order_code' => $outcome['transaction']->order_code,
            ]
        );

        return $this->successResponse([
            'wallet' => new WalletResource($outcome['wallet']),
            'transaction' => new TransactionResource($outcome['transaction']),
        ], 'Permintaan penarikan dana berhasil dibuat.', 201);
    }
}
