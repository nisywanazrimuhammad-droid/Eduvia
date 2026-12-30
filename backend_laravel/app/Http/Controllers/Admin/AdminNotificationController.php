<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Notification;
use App\Models\User;
use App\Services\FcmService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;
use Illuminate\View\View;

class AdminNotificationController extends Controller
{
    public function __construct(
        protected FcmService $fcmService
    ) {
    }

    /**
     * Render the push notification broadcast form and recent notification history.
     */
    public function index(Request $request): View
    {
        $categoryFilter = (string) $request->query('category', 'all');
        $search = trim((string) $request->query('search', ''));

        $query = Notification::query()->with('user.role');

        if ($categoryFilter !== '' && $categoryFilter !== 'all') {
            $query->where('category', $categoryFilter);
        }

        if ($search !== '') {
            $query->where(function ($sub) use ($search) {
                $sub->where('title', 'like', "%{$search}%")
                    ->orWhere('body', 'like', "%{$search}%")
                    ->orWhereHas('user', fn ($uq) => $uq->where('name', 'like', "%{$search}%"));
            });
        }

        $notifications = $query
            ->orderByDesc('sent_at')
            ->orderByDesc('id')
            ->paginate(15)
            ->withQueryString();

        $users = User::query()
            ->with('role')
            ->orderBy('name')
            ->get(['id', 'role_id', 'name', 'email']);

        $categories = [
            'general' => 'Umum / Pengumuman',
            'course' => 'Kursus',
            'schedule' => 'Jadwal Mengajar',
            'transaction' => 'Transaksi / Dompet',
            'assignment' => 'Tugas / Kuis',
            'discussion' => 'Diskusi',
            'message' => 'Pesan',
        ];

        return view('admin.notifications.index', compact(
            'notifications',
            'users',
            'categories',
            'categoryFilter',
            'search',
        ));
    }

    /**
     * Persist notifications in MySQL and send FCM push to a specific user or role target.
     */
    public function send(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'target_type' => ['required', 'in:specific,all,instructor,student'],
            'user_id' => ['required_if:target_type,specific', 'nullable', 'integer', 'exists:users,id'],
            'category' => ['required', 'in:general,course,schedule,transaction,assignment,discussion,message'],
            'title' => ['required', 'string', 'max:150'],
            'body' => ['required', 'string', 'max:1000'],
        ], [
            'user_id.required_if' => 'Pilih pengguna tujuan jika target adalah pengguna tertentu.',
            'title.required' => 'Judul notifikasi wajib diisi.',
            'body.required' => 'Isi pesan notifikasi wajib diisi.',
        ]);

        $recipients = $this->resolveRecipients(
            targetType: $validated['target_type'],
            userId: isset($validated['user_id']) ? (int) $validated['user_id'] : null,
        );

        if ($recipients->isEmpty()) {
            return back()
                ->withInput()
                ->with('error', 'Tidak ditemukan penerima yang sesuai untuk target yang dipilih.');
        }

        $savedCount = 0;
        $pushSuccessCount = 0;

        foreach ($recipients as $recipient) {
            $result = $this->fcmService->safeSendToUser(
                user: $recipient,
                title: trim($validated['title']),
                body: trim($validated['body']),
                category: $validated['category'],
                data: [
                    'source' => 'admin_panel',
                    'target_type' => $validated['target_type'],
                ]
            );

            if ($result !== null) {
                $savedCount++;
                $pushSuccessCount += (int) ($result['sent_count'] ?? 0);
            }
        }

        return redirect()
            ->route('admin.notifications.index')
            ->with('success', "Notifikasi tersimpan untuk {$savedCount} pengguna (push terkirim ke {$pushSuccessCount} perangkat aktif).");
    }

    /**
     * Resolve recipient users according to selected broadcast scope.
     *
     * @return Collection<int, User>
     */
    private function resolveRecipients(string $targetType, ?int $userId): Collection
    {
        return match ($targetType) {
            'specific' => $userId !== null
                ? User::query()->where('id', $userId)->get()
                : collect(),
            'instructor', 'student' => User::query()
                ->whereHas('role', fn ($q) => $q->where('name', $targetType))
                ->get(),
            'all' => User::query()
                ->whereHas('role', fn ($q) => $q->whereIn('name', ['instructor', 'student']))
                ->get(),
            default => collect(),
        };
    }
}
