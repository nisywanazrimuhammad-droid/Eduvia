<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\View\View;

class AdminAuthController extends Controller
{
    /**
     * Show the AdminLTE web login page or redirect authenticated admins to the dashboard.
     */
    public function showLoginForm(Request $request): View|RedirectResponse
    {
        if (Auth::check()) {
            $user = $request->user()?->loadMissing('role');

            if ($user && $user->hasRole('admin')) {
                return redirect()->route('admin.dashboard');
            }

            $this->terminateSession($request);

            return redirect()
                ->route('admin.login')
                ->with('error', 'Halaman ini khusus untuk akun Administrator.');
        }

        return view('admin.auth.login');
    }

    /**
     * Authenticate an administrator via standard Laravel session guard.
     */
    public function login(Request $request): RedirectResponse
    {
        $credentials = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
        ], [
            'email.required' => 'Email wajib diisi.',
            'email.email' => 'Format email tidak valid.',
            'password.required' => 'Kata sandi wajib diisi.',
        ]);

        if (! Auth::attempt($credentials, $request->boolean('remember'))) {
            return back()
                ->withInput($request->only('email', 'remember'))
                ->withErrors(['email' => 'Email atau kata sandi tidak valid.']);
        }

        $user = $request->user()?->loadMissing('role');
        if (! $user || ! $user->hasRole('admin')) {
            $this->terminateSession($request);

            return back()
                ->withInput($request->only('email', 'remember'))
                ->withErrors(['email' => 'Akses ditolak. Akun ini bukan Administrator.']);
        }

        $request->session()->regenerate();

        return redirect()
            ->intended(route('admin.dashboard'))
            ->with('success', "Selamat datang, {$user->name}!");
    }

    /**
     * Log out the current web session safely.
     */
    public function logout(Request $request): RedirectResponse
    {
        $this->terminateSession($request);

        return redirect()
            ->route('admin.login')
            ->with('success', 'Anda telah keluar dari Panel Admin.');
    }

    private function terminateSession(Request $request): void
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
    }
}
