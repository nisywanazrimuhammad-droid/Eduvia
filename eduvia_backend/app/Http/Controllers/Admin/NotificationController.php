<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AppNotification;
use App\Models\User;
use App\Services\FcmService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class NotificationController extends Controller
{
    public function index(): View
    {
        $notifications = AppNotification::with('user')
            ->latest()
            ->paginate(15);

        $students = User::where('role', 'student')
            ->where('is_active', true)
            ->orderBy('name')
            ->get();

        return view('admin.notifications.index', compact('notifications', 'students'));
    }

    public function store(Request $request, FcmService $fcmService): RedirectResponse
    {
        $validated = $request->validate([
            'target' => ['required', 'string'], // 'all' or student user_id
            'title' => ['required', 'string', 'max:180'],
            'body' => ['required', 'string', 'max:1000'],
            'type' => ['required', 'string', 'in:general,promo,course,payment,shipment'],
        ]);

        if ($validated['target'] === 'all') {
            $students = User::where('role', 'student')->where('is_active', true)->get();
            $fcmSent = 0;

            foreach ($students as $student) {
                AppNotification::create([
                    'user_id' => $student->id,
                    'title' => $validated['title'],
                    'body' => $validated['body'],
                    'type' => $validated['type'],
                    'is_read' => false,
                    'sent_at' => now(),
                ]);

                $res = $fcmService->sendToUser($student, $validated['title'], $validated['body'], [
                    'type' => $validated['type'],
                ]);
                $fcmSent += (int) ($res['sent_count'] ?? 0);
            }

            return back()->with('success', "Notifikasi berhasil dikirim ke {$students->count()} pelajar (FCM terkirim ke {$fcmSent} perangkat).");
        }

        $student = User::where('role', 'student')->findOrFail((int) $validated['target']);
        AppNotification::create([
            'user_id' => $student->id,
            'title' => $validated['title'],
            'body' => $validated['body'],
            'type' => $validated['type'],
            'is_read' => false,
            'sent_at' => now(),
        ]);

        $res = $fcmService->sendToUser($student, $validated['title'], $validated['body'], [
            'type' => $validated['type'],
        ]);

        $fcmNote = ($res['sent_count'] ?? 0) > 0
            ? "FCM terkirim ke {$res['sent_count']} perangkat."
            : ($res['skipped_reason'] ?? 'Tersimpan di database notifikasi aplikasi.');

        return back()->with('success', "Notifikasi berhasil dikirim ke {$student->name}. {$fcmNote}");
    }
}
