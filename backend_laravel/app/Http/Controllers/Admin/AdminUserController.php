<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Role;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class AdminUserController extends Controller
{
    /**
     * List platform users with search, role filter, and verification status filter.
     */
    public function index(Request $request): View
    {
        $search = trim((string) $request->query('search', ''));
        $roleFilter = (string) $request->query('role', 'all');
        $verifiedFilter = (string) $request->query('verified', 'all');

        $query = User::query()
            ->with(['role', 'wallet'])
            ->withCount(['courses', 'enrollments']);

        if ($search !== '') {
            $query->where(function ($sub) use ($search) {
                $sub->where('name', 'like', "%{$search}%")
                    ->orWhere('email', 'like', "%{$search}%")
                    ->orWhere('university', 'like', "%{$search}%")
                    ->orWhere('nip', 'like', "%{$search}%");
            });
        }

        if ($roleFilter !== '' && $roleFilter !== 'all') {
            $query->whereHas('role', fn ($q) => $q->where('name', $roleFilter));
        }

        if ($verifiedFilter === '1') {
            $query->where('is_verified', true);
        } elseif ($verifiedFilter === '0') {
            $query->where('is_verified', false);
        }

        $users = $query
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->paginate(15)
            ->withQueryString();

        $roles = Role::query()->orderBy('id')->get();

        return view('admin.users.index', compact(
            'users',
            'roles',
            'search',
            'roleFilter',
            'verifiedFilter',
        ));
    }

    /**
     * Show detailed profile, wallet summary, courses, and transactions of a user.
     */
    public function show(User $user): View
    {
        $user->load(['role', 'wallet', 'bankAccounts'])
            ->loadCount(['courses', 'schedules', 'enrollments', 'transactions']);

        $recentCourses = $user->courses()
            ->with('category')
            ->withCount('enrollments')
            ->orderByDesc('created_at')
            ->limit(10)
            ->get();

        $recentTransactions = $user->transactions()
            ->with(['course', 'bankAccount'])
            ->orderByDesc('created_at')
            ->limit(10)
            ->get();

        $roles = Role::query()->orderBy('id')->get();

        return view('admin.users.show', compact(
            'user',
            'roles',
            'recentCourses',
            'recentTransactions',
        ));
    }

    /**
     * Update a user's role assignment and verification/active status.
     */
    public function update(Request $request, User $user): RedirectResponse
    {
        $validated = $request->validate([
            'role_id' => ['required', 'integer', 'exists:roles,id'],
            'is_verified' => ['required', 'boolean'],
        ]);

        $targetRole = Role::query()->findOrFail((int) $validated['role_id']);

        if ($user->id === $request->user()->id && $targetRole->name !== 'admin') {
            return back()->with('error', 'Anda tidak dapat mengubah role Admin pada akun yang sedang aktif digunakan.');
        }

        $user->update([
            'role_id' => $targetRole->id,
            'is_verified' => (bool) $validated['is_verified'],
        ]);

        return back()->with('success', "Data pengguna {$user->name} berhasil diperbarui.");
    }
}
