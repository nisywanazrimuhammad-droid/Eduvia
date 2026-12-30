<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\View\View;

class UserController extends Controller
{
    public function index(): View
    {
        $students = User::with(['deviceTokens' => fn ($q) => $q->where('is_active', true)->latest('last_used_at')])
            ->withCount(['enrollments', 'orders'])
            ->where('role', 'student')
            ->latest()
            ->paginate(15);

        return view('admin.users.index', compact('students'));
    }

    public function toggleActive(int $id): RedirectResponse
    {
        $student = User::where('role', 'student')->findOrFail($id);
        $student->update(['is_active' => ! $student->is_active]);

        $statusLabel = $student->is_active ? 'diaktifkan' : 'dinonaktifkan';

        return back()->with('success', "Akun pelajar {$student->name} berhasil {$statusLabel}.");
    }
}
