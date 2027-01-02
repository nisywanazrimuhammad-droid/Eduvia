<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\BankAccount;
use App\Models\Course;
use App\Models\Enrollment;
use App\Models\Lesson;
use App\Models\Schedule;
use App\Models\User;
use App\Models\Wallet;
use App\Models\Withdrawal;
use App\Services\JitsiMeetService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class InstructorController extends Controller
{
    use ApiResponse;

    public function __construct(
        private readonly JitsiMeetService $jitsiMeetService
    ) {}

    private function isAdmin(User $user): bool
    {
        return $user->role === 'admin';
    }

    private function canManageCourse(User $user, Course $course): bool
    {
        return $this->isAdmin($user) || (int) $course->instructor_id === (int) $user->id;
    }

    private function getOrCreateWallet(User $user): Wallet
    {
        return Wallet::firstOrCreate(
            ['user_id' => $user->id],
            ['balance' => 0, 'monthly_income' => 0]
        );
    }

    public function dashboard(Request $request): JsonResponse
    {
        $user = $request->user();
        $courseQuery = Course::query();

        if (! $this->isAdmin($user)) {
            $courseQuery->where('instructor_id', $user->id);
        }

        $courseIds = (clone $courseQuery)->pluck('id');
        $wallet = $this->getOrCreateWallet($user);

        $upcomingSchedules = Schedule::whereIn('course_id', $courseIds)
            ->where('scheduled_at', '>=', now())
            ->where('status', 'scheduled')
            ->count();

        $pendingWithdrawals = Withdrawal::where('user_id', $user->id)
            ->where('status', 'pending')
            ->count();

        return $this->successResponse([
            'total_courses' => $courseIds->count(),
            'total_lessons' => Lesson::whereIn('course_id', $courseIds)->count(),
            'total_students' => Enrollment::whereIn('course_id', $courseIds)->distinct('user_id')->count('user_id'),
            'upcoming_schedules' => $upcomingSchedules,
            'wallet' => [
                'balance' => (float) $wallet->balance,
                'monthly_income' => (float) $wallet->monthly_income,
                'pending_withdrawals' => $pendingWithdrawals,
            ],
        ], 'Ringkasan dashboard pengajar berhasil diambil.');
    }

    public function courses(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Course::with(['category'])->withCount(['lessons', 'enrollments', 'schedules']);

        if (! $this->isAdmin($user)) {
            $query->where('instructor_id', $user->id);
        }

        $paginator = $query->orderByDesc('created_at')->paginate(
            min(max((int) $request->integer('per_page', 15), 1), 100)
        );

        return $this->paginatedResponse($paginator, $paginator->items(), 'Daftar kursus pengajar berhasil diambil.');
    }

    public function storeCourse(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'category_id' => ['required', 'integer', 'exists:categories,id'],
            'title' => ['required', 'string', 'max:200'],
            'summary' => ['nullable', 'string', 'max:500'],
            'description' => ['nullable', 'string'],
            'price' => ['required', 'numeric', 'min:0'],
            'original_price' => ['nullable', 'numeric', 'min:0'],
            'thumbnail' => ['nullable', 'string', 'max:500'],
            'tag' => ['nullable', 'string', 'max:60'],
            'is_available' => ['nullable', 'boolean'],
        ]);

        $user = $request->user();
        $slug = Str::slug($validated['title']).'-'.strtolower(Str::random(5));

        $course = Course::create([
            'category_id' => $validated['category_id'],
            'instructor_id' => $user->id,
            'instructor' => $user->name,
            'title' => $validated['title'],
            'slug' => $slug,
            'summary' => $validated['summary'] ?? null,
            'description' => $validated['description'] ?? '',
            'price' => $validated['price'],
            'original_price' => $validated['original_price'] ?? null,
            'thumbnail' => $validated['thumbnail'] ?? null,
            'tag' => $validated['tag'] ?? null,
            'is_available' => $validated['is_available'] ?? true,
        ]);

        return $this->successResponse($course->load('category'), 'Kursus berhasil dibuat.', 201);
    }

    public function updateCourse(Request $request, int $id): JsonResponse
    {
        $course = Course::findOrFail($id);
        if (! $this->canManageCourse($request->user(), $course)) {
            return $this->errorResponse('Anda tidak memiliki izin mengubah kursus ini.', 403);
        }

        $validated = $request->validate([
            'category_id' => ['sometimes', 'integer', 'exists:categories,id'],
            'title' => ['sometimes', 'string', 'max:200'],
            'summary' => ['nullable', 'string', 'max:500'],
            'description' => ['nullable', 'string'],
            'price' => ['sometimes', 'numeric', 'min:0'],
            'original_price' => ['nullable', 'numeric', 'min:0'],
            'thumbnail' => ['nullable', 'string', 'max:500'],
            'tag' => ['nullable', 'string', 'max:60'],
            'is_available' => ['sometimes', 'boolean'],
        ]);

        $course->update($validated);

        return $this->successResponse($course->fresh('category'), 'Kursus berhasil diperbarui.');
    }

    public function destroyCourse(Request $request, int $id): JsonResponse
    {
        $course = Course::findOrFail($id);
        if (! $this->canManageCourse($request->user(), $course)) {
            return $this->errorResponse('Anda tidak memiliki izin menghapus kursus ini.', 403);
        }

        $course->delete();

        return $this->successResponse(null, 'Kursus berhasil dihapus.');
    }

    public function lessons(Request $request, int $courseId): JsonResponse
    {
        $course = Course::findOrFail($courseId);
        if (! $this->canManageCourse($request->user(), $course)) {
            return $this->errorResponse('Anda tidak memiliki izin mengakses materi kursus ini.', 403);
        }

        return $this->successResponse($course->lessons()->get(), 'Daftar materi berhasil diambil.');
    }

    public function storeLesson(Request $request, int $courseId): JsonResponse
    {
        $course = Course::findOrFail($courseId);
        if (! $this->canManageCourse($request->user(), $course)) {
            return $this->errorResponse('Anda tidak memiliki izin menambah materi pada kursus ini.', 403);
        }

        $validated = $request->validate([
            'title' => ['required', 'string', 'max:200'],
            'description' => ['nullable', 'string'],
            'video_url' => ['nullable', 'string', 'max:500'],
            'thumbnail' => ['nullable', 'string', 'max:500'],
            'duration_seconds' => ['nullable', 'integer', 'min:0'],
            'order_index' => ['nullable', 'integer', 'min:0'],
            'is_preview' => ['nullable', 'boolean'],
            'is_published' => ['nullable', 'boolean'],
        ]);

        $nextOrder = (int) ($course->lessons()->max('order_index') ?? 0) + 1;

        $lesson = $course->lessons()->create([
            'title' => $validated['title'],
            'description' => $validated['description'] ?? null,
            'video_url' => $validated['video_url'] ?? null,
            'thumbnail' => $validated['thumbnail'] ?? null,
            'duration_seconds' => $validated['duration_seconds'] ?? 0,
            'order_index' => $validated['order_index'] ?? $nextOrder,
            'is_preview' => $validated['is_preview'] ?? false,
            'is_published' => $validated['is_published'] ?? true,
        ]);

        return $this->successResponse($lesson, 'Materi berhasil ditambahkan.', 201);
    }

    public function updateLesson(Request $request, int $lessonId): JsonResponse
    {
        $lesson = Lesson::with('course')->findOrFail($lessonId);
        if (! $this->canManageCourse($request->user(), $lesson->course)) {
            return $this->errorResponse('Anda tidak memiliki izin mengubah materi ini.', 403);
        }

        $validated = $request->validate([
            'title' => ['sometimes', 'string', 'max:200'],
            'description' => ['nullable', 'string'],
            'video_url' => ['nullable', 'string', 'max:500'],
            'thumbnail' => ['nullable', 'string', 'max:500'],
            'duration_seconds' => ['nullable', 'integer', 'min:0'],
            'order_index' => ['nullable', 'integer', 'min:0'],
            'is_preview' => ['nullable', 'boolean'],
            'is_published' => ['nullable', 'boolean'],
        ]);

        $lesson->update($validated);

        return $this->successResponse($lesson->fresh(), 'Materi berhasil diperbarui.');
    }

    public function destroyLesson(Request $request, int $lessonId): JsonResponse
    {
        $lesson = Lesson::with('course')->findOrFail($lessonId);
        if (! $this->canManageCourse($request->user(), $lesson->course)) {
            return $this->errorResponse('Anda tidak memiliki izin menghapus materi ini.', 403);
        }

        $lesson->delete();

        return $this->successResponse(null, 'Materi berhasil dihapus.');
    }

    public function schedules(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Schedule::with('course');

        if (! $this->isAdmin($user)) {
            $query->where(function ($q) use ($user) {
                $q->where('instructor_id', $user->id)
                    ->orWhereHas('course', fn ($cq) => $cq->where('instructor_id', $user->id));
            });
        }

        return $this->successResponse(
            $query->orderBy('scheduled_at')->get(),
            'Daftar jadwal kelas berhasil diambil.'
        );
    }

    public function storeSchedule(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'course_id' => ['required', 'integer', 'exists:courses,id'],
            'title' => ['required', 'string', 'max:180'],
            'description' => ['nullable', 'string'],
            'scheduled_at' => ['required', 'date'],
            'duration_minutes' => ['nullable', 'integer', 'min:15', 'max:480'],
            'mode' => ['nullable', 'in:online,offline'],
            'room' => ['nullable', 'string', 'max:120'],
            'meeting_url' => ['nullable', 'url', 'max:500'],
        ]);

        $course = Course::findOrFail($validated['course_id']);
        if (! $this->canManageCourse($request->user(), $course)) {
            return $this->errorResponse('Anda tidak memiliki izin membuat jadwal untuk kursus ini.', 403);
        }

        $mode = $validated['mode'] ?? 'online';
        $meetingUrl = $mode === 'online'
            ? $this->jitsiMeetService->normalizeOrGenerate($validated['meeting_url'] ?? null, $course->id)
            : ($validated['meeting_url'] ?? null);

        $schedule = Schedule::create([
            'course_id' => $course->id,
            'instructor_id' => $request->user()->id,
            'title' => $validated['title'],
            'description' => $validated['description'] ?? null,
            'scheduled_at' => $validated['scheduled_at'],
            'duration_minutes' => $validated['duration_minutes'] ?? 90,
            'mode' => $mode,
            'room' => $validated['room'] ?? null,
            'meeting_url' => $meetingUrl,
            'status' => 'scheduled',
        ]);

        return $this->successResponse($schedule->load('course'), 'Jadwal kelas berhasil dibuat.', 201);
    }

    public function updateSchedule(Request $request, int $id): JsonResponse
    {
        $schedule = Schedule::with('course')->findOrFail($id);
        if (! $this->canManageCourse($request->user(), $schedule->course)) {
            return $this->errorResponse('Anda tidak memiliki izin mengubah jadwal ini.', 403);
        }

        $validated = $request->validate([
            'title' => ['sometimes', 'string', 'max:180'],
            'description' => ['nullable', 'string'],
            'scheduled_at' => ['sometimes', 'date'],
            'duration_minutes' => ['sometimes', 'integer', 'min:15', 'max:480'],
            'mode' => ['sometimes', 'in:online,offline'],
            'room' => ['nullable', 'string', 'max:120'],
            'meeting_url' => ['nullable', 'url', 'max:500'],
            'status' => ['sometimes', 'in:scheduled,ongoing,completed,cancelled'],
        ]);

        $schedule->update($validated);

        return $this->successResponse($schedule->fresh('course'), 'Jadwal kelas berhasil diperbarui.');
    }

    public function destroySchedule(Request $request, int $id): JsonResponse
    {
        $schedule = Schedule::with('course')->findOrFail($id);
        if (! $this->canManageCourse($request->user(), $schedule->course)) {
            return $this->errorResponse('Anda tidak memiliki izin menghapus jadwal ini.', 403);
        }

        $schedule->delete();

        return $this->successResponse(null, 'Jadwal kelas berhasil dihapus.');
    }

    public function wallet(Request $request): JsonResponse
    {
        $user = $request->user();
        $wallet = $this->getOrCreateWallet($user);

        return $this->successResponse([
            'balance' => (float) $wallet->balance,
            'monthly_income' => (float) $wallet->monthly_income,
            'bank_accounts' => $user->bankAccounts()->orderByDesc('is_primary')->get(),
            'recent_withdrawals' => $user->withdrawals()->with('bankAccount')->latest()->limit(10)->get(),
        ], 'Data dompet pengajar berhasil diambil.');
    }

    public function bankAccounts(Request $request): JsonResponse
    {
        return $this->successResponse(
            $request->user()->bankAccounts()->orderByDesc('is_primary')->get(),
            'Daftar rekening bank berhasil diambil.'
        );
    }

    public function storeBankAccount(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'bank_name' => ['required', 'string', 'max:80'],
            'account_number' => ['required', 'string', 'max:50'],
            'account_holder' => ['required', 'string', 'max:120'],
            'is_primary' => ['nullable', 'boolean'],
        ]);

        $user = $request->user();
        $isPrimary = (bool) ($validated['is_primary'] ?? false);

        $account = DB::transaction(function () use ($user, $validated, $isPrimary) {
            if ($isPrimary || ! $user->bankAccounts()->exists()) {
                $user->bankAccounts()->update(['is_primary' => false]);
                $isPrimary = true;
            }

            return $user->bankAccounts()->create([
                'bank_name' => $validated['bank_name'],
                'account_number' => $validated['account_number'],
                'account_holder' => $validated['account_holder'],
                'is_primary' => $isPrimary,
            ]);
        });

        return $this->successResponse($account, 'Rekening bank berhasil ditambahkan.', 201);
    }

    public function destroyBankAccount(Request $request, int $id): JsonResponse
    {
        $account = BankAccount::where('user_id', $request->user()->id)->findOrFail($id);
        $account->delete();

        return $this->successResponse(null, 'Rekening bank berhasil dihapus.');
    }

    public function withdrawals(Request $request): JsonResponse
    {
        $paginator = $request->user()->withdrawals()
            ->with('bankAccount')
            ->latest()
            ->paginate(min(max((int) $request->integer('per_page', 15), 1), 100));

        return $this->paginatedResponse($paginator, $paginator->items(), 'Riwayat penarikan saldo berhasil diambil.');
    }

    public function requestWithdrawal(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'bank_account_id' => ['required', 'integer', 'exists:bank_accounts,id'],
            'amount' => ['required', 'numeric', 'min:10000'],
            'notes' => ['nullable', 'string', 'max:255'],
        ]);

        $user = $request->user();
        $bankAccount = BankAccount::where('user_id', $user->id)->find($validated['bank_account_id']);
        if (! $bankAccount) {
            return $this->errorResponse('Rekening bank tidak ditemukan pada akun Anda.', 422);
        }

        $amount = round((float) $validated['amount'], 2);

        $withdrawal = DB::transaction(function () use ($user, $bankAccount, $amount, $validated) {
            $wallet = Wallet::where('user_id', $user->id)->lockForUpdate()->first();
            if (! $wallet || (float) $wallet->balance < $amount) {
                return null;
            }

            $wallet->update([
                'balance' => round((float) $wallet->balance - $amount, 2),
            ]);

            return Withdrawal::create([
                'user_id' => $user->id,
                'bank_account_id' => $bankAccount->id,
                'withdrawal_code' => 'WD-'.now()->format('YmdHis').'-'.strtoupper(Str::random(4)),
                'amount' => $amount,
                'status' => 'pending',
                'notes' => $validated['notes'] ?? null,
            ]);
        });

        if (! $withdrawal) {
            return $this->errorResponse('Saldo dompet tidak mencukupi untuk penarikan ini.', 422);
        }

        return $this->successResponse(
            $withdrawal->load('bankAccount'),
            'Permintaan penarikan saldo berhasil diajukan.',
            201
        );
    }
}
