<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreBankAccountRequest;
use App\Http\Requests\Api\UpdateBankAccountRequest;
use App\Http\Resources\BankAccountResource;
use App\Models\BankAccount;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class BankAccountController extends Controller
{
    use ApiResponses;

    public function index(Request $request): JsonResponse
    {
        $accounts = $request->user()
            ->bankAccounts()
            ->orderByDesc('is_primary')
            ->orderByDesc('id')
            ->get();

        return $this->successResponse(
            BankAccountResource::collection($accounts),
            'Daftar rekening bank dan e-wallet berhasil diambil.'
        );
    }

    public function store(StoreBankAccountRequest $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();

        $account = DB::transaction(function () use ($user, $validated) {
            $hasExisting = $user->bankAccounts()->exists();
            $shouldBePrimary = ! $hasExisting || (bool) ($validated['is_primary'] ?? false);

            if ($shouldBePrimary) {
                $user->bankAccounts()->update(['is_primary' => false]);
            }

            return $user->bankAccounts()->create([
                'bank_name' => $validated['bank_name'],
                'account_number' => $validated['account_number'],
                'account_holder' => $validated['account_holder'],
                'account_type' => $validated['account_type'] ?? 'bank',
                'is_primary' => $shouldBePrimary,
                'is_verified' => true,
            ]);
        });

        return $this->successResponse(
            new BankAccountResource($account),
            'Rekening bank/e-wallet berhasil ditambahkan.',
            201
        );
    }

    public function update(UpdateBankAccountRequest $request, BankAccount $bankAccount): JsonResponse
    {
        $user = $request->user();
        if (! $this->isOwnerOrAdmin($user, $bankAccount->user_id)) {
            return $this->errorResponse('Anda tidak memiliki izin mengubah rekening ini.', 403);
        }

        $validated = $request->validated();

        DB::transaction(function () use ($bankAccount, $validated) {
            if (! empty($validated['is_primary'])) {
                BankAccount::query()
                    ->where('user_id', $bankAccount->user_id)
                    ->where('id', '!=', $bankAccount->id)
                    ->update(['is_primary' => false]);
            }

            $bankAccount->update($validated);
        });

        return $this->successResponse(
            new BankAccountResource($bankAccount->fresh()),
            'Data rekening bank/e-wallet berhasil diperbarui.'
        );
    }

    public function setPrimary(Request $request, BankAccount $bankAccount): JsonResponse
    {
        if (! $this->isOwnerOrAdmin($request->user(), $bankAccount->user_id)) {
            return $this->errorResponse('Anda tidak memiliki izin mengubah rekening utama ini.', 403);
        }

        DB::transaction(function () use ($bankAccount) {
            BankAccount::query()
                ->where('user_id', $bankAccount->user_id)
                ->update(['is_primary' => false]);

            $bankAccount->update(['is_primary' => true]);
        });

        return $this->successResponse(
            new BankAccountResource($bankAccount->fresh()),
            'Rekening utama berhasil diperbarui.'
        );
    }

    public function destroy(Request $request, BankAccount $bankAccount): JsonResponse
    {
        if (! $this->isOwnerOrAdmin($request->user(), $bankAccount->user_id)) {
            return $this->errorResponse('Anda tidak memiliki izin menghapus rekening ini.', 403);
        }

        DB::transaction(function () use ($bankAccount) {
            $ownerId = $bankAccount->user_id;
            $wasPrimary = (bool) $bankAccount->is_primary;

            $bankAccount->delete();

            if ($wasPrimary) {
                $replacement = BankAccount::query()
                    ->where('user_id', $ownerId)
                    ->latest('id')
                    ->first();

                $replacement?->update(['is_primary' => true]);
            }
        });

        return $this->successResponse(
            null,
            'Rekening bank/e-wallet berhasil dihapus.'
        );
    }
}
