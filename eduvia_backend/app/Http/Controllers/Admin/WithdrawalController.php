<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Wallet;
use App\Models\Withdrawal;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\View\View;

class WithdrawalController extends Controller
{
    public function index(): View
    {
        $wallets = Wallet::with('user')
            ->orderByDesc('balance')
            ->get();

        $withdrawals = Withdrawal::with(['user', 'bankAccount', 'processor'])
            ->latest()
            ->paginate(15);

        return view('admin.withdrawals.index', compact('wallets', 'withdrawals'));
    }

    public function approve(Request $request, int $id): RedirectResponse
    {
        $withdrawal = Withdrawal::findOrFail($id);

        if ($withdrawal->status !== 'pending') {
            return back()->withErrors(['status' => 'Penarikan ini sudah diproses sebelumnya.']);
        }

        $withdrawal->update([
            'status' => 'approved',
            'admin_notes' => $request->input('admin_notes'),
            'processed_by' => auth()->id(),
            'processed_at' => now(),
        ]);

        return back()->with('success', "Penarikan {$withdrawal->withdrawal_code} berhasil disetujui.");
    }

    public function reject(Request $request, int $id): RedirectResponse
    {
        $validated = $request->validate([
            'admin_notes' => ['nullable', 'string', 'max:255'],
        ]);

        $processed = DB::transaction(function () use ($id, $validated) {
            $withdrawal = Withdrawal::lockForUpdate()->findOrFail($id);
            if ($withdrawal->status !== 'pending') {
                return null;
            }

            $withdrawal->update([
                'status' => 'rejected',
                'admin_notes' => $validated['admin_notes'] ?? 'Ditolak oleh administrator.',
                'processed_by' => auth()->id(),
                'processed_at' => now(),
            ]);

            $wallet = Wallet::where('user_id', $withdrawal->user_id)->lockForUpdate()->first();
            if ($wallet) {
                $wallet->update([
                    'balance' => round((float) $wallet->balance + (float) $withdrawal->amount, 2),
                ]);
            }

            return $withdrawal;
        });

        if (! $processed) {
            return back()->withErrors(['status' => 'Penarikan ini sudah diproses sebelumnya.']);
        }

        return back()->with('success', "Penarikan {$processed->withdrawal_code} ditolak dan saldo telah dikembalikan.");
    }
}
