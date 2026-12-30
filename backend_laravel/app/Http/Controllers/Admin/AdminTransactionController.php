<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Transaction;
use App\Models\Wallet;
use App\Services\FcmService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\View\View;

class AdminTransactionController extends Controller
{
    public function __construct(
        protected FcmService $fcmService
    ) {
    }

    /**
     * Display all platform transactions with type, status, and keyword filters.
     */
    public function index(Request $request): View
    {
        $search = trim((string) $request->query('search', ''));
        $typeFilter = (string) $request->query('type', 'all');
        $statusFilter = (string) $request->query('status', 'all');

        $query = Transaction::query()->with(['user', 'course', 'bankAccount', 'payment']);

        if ($search !== '') {
            $query->where(function ($sub) use ($search) {
                $sub->where('order_code', 'like', "%{$search}%")
                    ->orWhere('description', 'like', "%{$search}%")
                    ->orWhereHas('user', function ($uq) use ($search) {
                        $uq->where('name', 'like', "%{$search}%")
                            ->orWhere('email', 'like', "%{$search}%");
                    });
            });
        }

        if ($typeFilter !== '' && $typeFilter !== 'all') {
            $query->where('type', $typeFilter);
        }

        if ($statusFilter !== '' && $statusFilter !== 'all') {
            $query->where('status', $statusFilter);
        }

        $transactions = $query
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->paginate(15)
            ->withQueryString();

        $summary = [
            'total_count' => Transaction::query()->count(),
            'income_amount' => (float) Transaction::query()
                ->whereIn('type', ['instructor_income', 'course_purchase'])
                ->whereIn('status', ['paid', 'success'])
                ->sum('amount'),
            'withdrawal_success_amount' => (float) Transaction::query()
                ->where('type', 'withdrawal')
                ->whereIn('status', ['paid', 'success'])
                ->sum('amount'),
            'pending_withdrawals_count' => Transaction::query()
                ->where('type', 'withdrawal')
                ->where('status', 'pending')
                ->count(),
        ];

        return view('admin.transactions.index', compact(
            'transactions',
            'summary',
            'search',
            'typeFilter',
            'statusFilter',
        ));
    }

    /**
     * Display withdrawal requests prioritized by pending status for admin review.
     */
    public function withdrawals(Request $request): View
    {
        $statusFilter = (string) $request->query('status', 'all');
        $search = trim((string) $request->query('search', ''));

        $query = Transaction::query()
            ->where('type', 'withdrawal')
            ->with(['user.wallet', 'bankAccount']);

        if ($search !== '') {
            $query->where(function ($sub) use ($search) {
                $sub->where('order_code', 'like', "%{$search}%")
                    ->orWhereHas('user', function ($uq) use ($search) {
                        $uq->where('name', 'like', "%{$search}%")
                            ->orWhere('email', 'like', "%{$search}%");
                    });
            });
        }

        if ($statusFilter !== '' && $statusFilter !== 'all') {
            $query->where('status', $statusFilter);
        }

        $withdrawals = $query
            ->orderByRaw("CASE WHEN status = 'pending' THEN 0 ELSE 1 END")
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->paginate(15)
            ->withQueryString();

        $summary = [
            'pending_count' => Transaction::query()->where('type', 'withdrawal')->where('status', 'pending')->count(),
            'pending_amount' => (float) Transaction::query()->where('type', 'withdrawal')->where('status', 'pending')->sum('amount'),
            'approved_count' => Transaction::query()->where('type', 'withdrawal')->where('status', 'success')->count(),
            'approved_amount' => (float) Transaction::query()->where('type', 'withdrawal')->where('status', 'success')->sum('amount'),
            'rejected_count' => Transaction::query()->where('type', 'withdrawal')->where('status', 'rejected')->count(),
        ];

        return view('admin.withdrawals.index', compact(
            'withdrawals',
            'summary',
            'statusFilter',
            'search',
        ));
    }

    /**
     * Approve a pending withdrawal request and notify the instructor.
     */
    public function approveWithdrawal(Transaction $transaction): RedirectResponse
    {
        $result = $this->transitionWithdrawal($transaction->id, 'success');

        if (! $result['ok']) {
            return back()->with('error', $result['message']);
        }

        /** @var Transaction $updated */
        $updated = $result['transaction'];
        $formattedAmount = $this->formatRupiah((float) $updated->amount);

        $this->fcmService->safeSendToUser(
            user: $updated->user,
            title: 'Penarikan Dana Disetujui',
            body: "Pengajuan penarikan dana {$formattedAmount} ({$updated->order_code}) telah disetujui dan ditransfer.",
            category: 'transaction',
            data: [
                'transaction_id' => $updated->id,
                'order_code' => $updated->order_code,
                'status' => 'success',
            ]
        );

        return back()->with('success', "Penarikan dana {$updated->order_code} ({$formattedAmount}) berhasil disetujui.");
    }

    /**
     * Reject a pending withdrawal request, refund wallet balance atomically, and notify the instructor.
     */
    public function rejectWithdrawal(Request $request, Transaction $transaction): RedirectResponse
    {
        $validated = $request->validate([
            'reason' => ['nullable', 'string', 'max:180'],
        ]);

        $reason = filled($validated['reason'] ?? null) ? trim((string) $validated['reason']) : null;
        $result = $this->transitionWithdrawal($transaction->id, 'rejected', $reason);

        if (! $result['ok']) {
            return back()->with('error', $result['message']);
        }

        /** @var Transaction $updated */
        $updated = $result['transaction'];
        $formattedAmount = $this->formatRupiah((float) $updated->amount);
        $reasonSuffix = $reason !== null ? " Alasan: {$reason}" : '';

        $this->fcmService->safeSendToUser(
            user: $updated->user,
            title: 'Penarikan Dana Ditolak',
            body: "Pengajuan penarikan {$formattedAmount} ({$updated->order_code}) ditolak. Saldo telah dikembalikan ke dompet Anda.{$reasonSuffix}",
            category: 'transaction',
            data: [
                'transaction_id' => $updated->id,
                'order_code' => $updated->order_code,
                'status' => 'rejected',
            ]
        );

        return back()->with('success', "Penarikan dana {$updated->order_code} ditolak dan saldo {$formattedAmount} dikembalikan ke dompet pengajar.");
    }

    /**
     * Execute an atomic pending-withdrawal status transition (plus refund on rejection).
     *
     * @return array{ok: bool, message: string, transaction: Transaction|null}
     */
    private function transitionWithdrawal(int $transactionId, string $targetStatus, ?string $reason = null): array
    {
        return DB::transaction(function () use ($transactionId, $targetStatus, $reason) {
            $locked = Transaction::query()
                ->where('id', $transactionId)
                ->lockForUpdate()
                ->first();

            if (! $locked) {
                return [
                    'ok' => false,
                    'message' => 'Transaksi penarikan tidak ditemukan.',
                    'transaction' => null,
                ];
            }

            if ($locked->type !== 'withdrawal') {
                return [
                    'ok' => false,
                    'message' => 'Transaksi ini bukan permintaan penarikan dana.',
                    'transaction' => $locked,
                ];
            }

            if ($locked->status !== 'pending') {
                return [
                    'ok' => false,
                    'message' => "Transaksi {$locked->order_code} sudah berstatus {$locked->status} sebelumnya.",
                    'transaction' => $locked,
                ];
            }

            if ($targetStatus === 'rejected') {
                $wallet = Wallet::query()
                    ->where('user_id', $locked->user_id)
                    ->lockForUpdate()
                    ->first();

                if (! $wallet) {
                    $wallet = Wallet::query()->create([
                        'user_id' => $locked->user_id,
                        'balance' => 0,
                        'monthly_income' => 0,
                    ]);
                }

                $wallet->increment('balance', (float) $locked->amount);

                if ($reason !== null) {
                    $baseDescription = (string) ($locked->description ?? 'Penarikan Dana');
                    $locked->description = Str::limit("{$baseDescription} [Ditolak: {$reason}]", 250);
                }
            }

            $locked->status = $targetStatus;
            $locked->save();
            $locked->load(['user', 'bankAccount']);

            return [
                'ok' => true,
                'message' => 'OK',
                'transaction' => $locked,
            ];
        });
    }

    private function formatRupiah(float $amount): string
    {
        return 'Rp ' . number_format($amount, 0, ',', '.');
    }
}
