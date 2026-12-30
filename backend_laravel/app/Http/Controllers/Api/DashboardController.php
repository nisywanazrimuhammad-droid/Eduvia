<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Resources\CourseResource;
use App\Http\Resources\ScheduleResource;
use App\Http\Resources\TransactionResource;
use App\Http\Resources\WalletResource;
use App\Models\Course;
use App\Models\Discussion;
use App\Models\Enrollment;
use App\Models\Message;
use App\Models\Notification;
use App\Models\Schedule;
use App\Models\Submission;
use App\Models\Transaction;
use App\Models\Wallet;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    use ApiResponses;

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $targetInstructorId = $user->hasRole('admin') && $request->filled('instructor_id')
            ? $request->integer('instructor_id')
            : $user->id;

        $courseIds = Course::query()
            ->where('instructor_id', $targetInstructorId)
            ->pluck('id');

        $totalCourses = $courseIds->count();
        $activeCourses = Course::query()
            ->where('instructor_id', $targetInstructorId)
            ->where('status', 'active')
            ->count();
        $draftCourses = Course::query()
            ->where('instructor_id', $targetInstructorId)
            ->where('status', 'draft')
            ->count();

        $totalStudents = Enrollment::query()
            ->whereIn('course_id', $courseIds)
            ->distinct('student_id')
            ->count('student_id');

        $totalSchedules = Schedule::query()
            ->where('instructor_id', $targetInstructorId)
            ->count();

        $pendingSubmissions = Submission::query()
            ->whereHas('assignment', fn ($q) => $q->whereIn('course_id', $courseIds))
            ->where('is_submitted', true)
            ->where('is_graded', false)
            ->count();

        $unansweredDiscussions = Discussion::query()
            ->whereIn('course_id', $courseIds)
            ->where('is_answered', false)
            ->count();

        $unreadNotifications = Notification::query()
            ->where('user_id', $targetInstructorId)
            ->where('is_read', false)
            ->count();

        $unreadMessages = Message::query()
            ->where('receiver_id', $targetInstructorId)
            ->where('is_read', false)
            ->count();

        $wallet = Wallet::query()->firstOrCreate(
            ['user_id' => $targetInstructorId],
            ['balance' => 0, 'monthly_income' => 0]
        );

        $totalIncome = (float) Transaction::query()
            ->where('user_id', $targetInstructorId)
            ->whereIn('type', ['instructor_income', 'course_purchase'])
            ->whereIn('status', ['paid', 'success'])
            ->sum('amount');

        $totalWithdrawn = (float) Transaction::query()
            ->where('user_id', $targetInstructorId)
            ->where('type', 'withdrawal')
            ->whereIn('status', ['paid', 'success'])
            ->sum('amount');

        $recentCourses = Course::query()
            ->where('instructor_id', $targetInstructorId)
            ->with(['category', 'instructor.role'])
            ->withCount(['modules', 'enrollments', 'assignments', 'discussions'])
            ->orderByDesc('updated_at')
            ->limit(5)
            ->get();

        $schedules = Schedule::query()
            ->where('instructor_id', $targetInstructorId)
            ->with(['course'])
            ->orderBy('day_of_week')
            ->orderBy('start_time')
            ->limit(6)
            ->get();

        $recentTransactions = Transaction::query()
            ->where('user_id', $targetInstructorId)
            ->with(['course', 'bankAccount'])
            ->orderByDesc('created_at')
            ->limit(5)
            ->get();

        return $this->successResponse([
            'summary' => [
                'total_courses' => $totalCourses,
                'active_courses' => $activeCourses,
                'draft_courses' => $draftCourses,
                'total_students' => $totalStudents,
                'total_schedules' => $totalSchedules,
                'pending_submissions' => $pendingSubmissions,
                'unanswered_discussions' => $unansweredDiscussions,
                'unread_notifications' => $unreadNotifications,
                'unread_messages' => $unreadMessages,
                'total_income' => $totalIncome,
                'total_withdrawn' => $totalWithdrawn,
            ],
            'wallet' => new WalletResource($wallet),
            'recent_courses' => CourseResource::collection($recentCourses),
            'upcoming_schedules' => ScheduleResource::collection($schedules),
            'recent_transactions' => TransactionResource::collection($recentTransactions),
        ], 'Data statistik dashboard berhasil diambil.');
    }
}
