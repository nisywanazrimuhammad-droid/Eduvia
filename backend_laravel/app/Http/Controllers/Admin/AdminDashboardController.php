<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Course;
use App\Models\CourseCategory;
use App\Models\Enrollment;
use App\Models\Notification;
use App\Models\Schedule;
use App\Models\Transaction;
use App\Models\User;
use App\Models\Wallet;
use Illuminate\View\View;

class AdminDashboardController extends Controller
{
    /**
     * Display live overview metrics and recent platform activities from MySQL.
     */
    public function index(): View
    {
        $stats = [
            'total_users' => User::query()->count(),
            'total_instructors' => User::query()->whereHas('role', fn ($q) => $q->where('name', 'instructor'))->count(),
            'total_students' => User::query()->whereHas('role', fn ($q) => $q->where('name', 'student'))->count(),
            'total_admins' => User::query()->whereHas('role', fn ($q) => $q->where('name', 'admin'))->count(),
            'total_courses' => Course::query()->count(),
            'active_courses' => Course::query()->where('status', 'active')->count(),
            'draft_courses' => Course::query()->where('status', 'draft')->count(),
            'total_categories' => CourseCategory::query()->count(),
            'total_enrollments' => Enrollment::query()->count(),
            'total_schedules' => Schedule::query()->count(),
            'total_transactions' => Transaction::query()->count(),
            'total_income_amount' => (float) Transaction::query()
                ->whereIn('type', ['instructor_income', 'course_purchase'])
                ->whereIn('status', ['paid', 'success'])
                ->sum('amount'),
            'pending_withdrawals_count' => Transaction::query()
                ->where('type', 'withdrawal')
                ->where('status', 'pending')
                ->count(),
            'pending_withdrawals_amount' => (float) Transaction::query()
                ->where('type', 'withdrawal')
                ->where('status', 'pending')
                ->sum('amount'),
            'total_wallet_balance' => (float) Wallet::query()->sum('balance'),
            'total_notifications' => Notification::query()->count(),
        ];

        $recentTransactions = Transaction::query()
            ->with(['user', 'course', 'bankAccount'])
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->limit(8)
            ->get();

        $recentCourses = Course::query()
            ->with(['instructor', 'category'])
            ->withCount('enrollments')
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->limit(6)
            ->get();

        $pendingWithdrawals = Transaction::query()
            ->with(['user', 'bankAccount'])
            ->where('type', 'withdrawal')
            ->where('status', 'pending')
            ->orderByDesc('created_at')
            ->limit(5)
            ->get();

        return view('admin.dashboard', compact(
            'stats',
            'recentTransactions',
            'recentCourses',
            'pendingWithdrawals',
        ));
    }
}
