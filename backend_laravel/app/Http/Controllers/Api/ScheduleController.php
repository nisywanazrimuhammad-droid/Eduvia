<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreScheduleRequest;
use App\Http\Requests\Api\UpdateScheduleRequest;
use App\Http\Resources\ScheduleResource;
use App\Models\Course;
use App\Models\Schedule;
use App\Services\JitsiMeetService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ScheduleController extends Controller
{
    use ApiResponses;

    public function __construct(
        protected JitsiMeetService $jitsiMeetService
    ) {
    }

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Schedule::query()->with(['course', 'instructor.role']);

        if ($user->hasRole('admin')) {
            if ($request->filled('instructor_id')) {
                $query->where('instructor_id', $request->integer('instructor_id'));
            }
        } elseif ($user->hasRole('instructor')) {
            $query->where('instructor_id', $user->id);
        } else {
            $enrolledCourseIds = $user->enrollments()->pluck('course_id');
            $query->whereIn('course_id', $enrolledCourseIds);
        }

        if ($request->filled('course_id')) {
            $query->where('course_id', $request->integer('course_id'));
        }

        if ($request->filled('day_of_week') && $request->query('day_of_week') !== 'all') {
            $query->where('day_of_week', (string) $request->query('day_of_week'));
        }

        if ($request->has('is_offline')) {
            $query->where('is_offline', $request->boolean('is_offline'));
        }

        $paginator = $query->orderBy('day_of_week')->orderBy('start_time')->paginate(
            $this->resolvePerPage($request, 20)
        );

        return $this->paginatedResponse(
            $paginator,
            ScheduleResource::collection($paginator->getCollection()),
            'Daftar jadwal berhasil diambil.'
        );
    }

    public function store(StoreScheduleRequest $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();
        $course = Course::query()->with('enrollments.student')->findOrFail($validated['course_id']);

        if (! $this->isOwnerOrAdmin($user, $course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat membuat jadwal untuk kelas milik Anda sendiri.', 403);
        }

        $schedule = Schedule::query()->create([
            'course_id' => $course->id,
            'instructor_id' => $course->instructor_id,
            'title' => $validated['title'],
            'day_of_week' => $validated['day_of_week'],
            'start_time' => $validated['start_time'],
            'end_time' => $validated['end_time'],
            'room' => $validated['room'] ?? $course->room,
            'location_name' => $validated['location_name'] ?? $course->location_name,
            'address' => $validated['address'] ?? null,
            'latitude' => $validated['latitude'] ?? $course->latitude,
            'longitude' => $validated['longitude'] ?? $course->longitude,
            'is_offline' => (bool) ($validated['is_offline'] ?? false),
            'meeting_url' => $this->jitsiMeetService->normalizeOrGenerate(
                $validated['meeting_url'] ?? null,
                $course->id
            ),
        ]);

        foreach ($course->enrollments as $enrollment) {
            $this->safeNotifyUser(
                $enrollment->student,
                'Jadwal Kelas Baru',
                "{$schedule->title} dijadwalkan setiap {$schedule->day_of_week} ({$schedule->start_time} - {$schedule->end_time}).",
                'schedule',
                ['course_id' => $course->id, 'schedule_id' => $schedule->id]
            );
        }

        $schedule->load(['course', 'instructor.role']);

        return $this->successResponse(
            new ScheduleResource($schedule),
            'Jadwal mengajar berhasil dibuat.',
            201
        );
    }

    public function show(Request $request, Schedule $schedule): JsonResponse
    {
        $user = $request->user();
        $isEnrolled = $schedule->course()
            ->whereHas('enrollments', fn ($q) => $q->where('student_id', $user->id))
            ->exists();

        if (! $this->isOwnerOrAdmin($user, $schedule->instructor_id) && ! $isEnrolled) {
            return $this->errorResponse('Anda tidak memiliki akses untuk melihat jadwal ini.', 403);
        }

        $schedule->load(['course', 'instructor.role']);

        return $this->successResponse(
            new ScheduleResource($schedule),
            'Detail jadwal berhasil diambil.'
        );
    }

    public function update(UpdateScheduleRequest $request, Schedule $schedule): JsonResponse
    {
        $user = $request->user();
        if (! $this->isOwnerOrAdmin($user, $schedule->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat mengubah jadwal milik Anda sendiri.', 403);
        }

        $validated = $request->validated();
        if (isset($validated['course_id']) && (int) $validated['course_id'] !== $schedule->course_id) {
            $newCourse = Course::query()->findOrFail($validated['course_id']);
            if (! $this->isOwnerOrAdmin($user, $newCourse->instructor_id)) {
                return $this->errorResponse('Anda tidak memiliki akses ke kelas tujuan tersebut.', 403);
            }
            $validated['instructor_id'] = $newCourse->instructor_id;
        }

        $targetCourseId = $validated['course_id'] ?? $schedule->course_id;
        if (array_key_exists('meeting_url', $validated)) {
            $validated['meeting_url'] = $this->jitsiMeetService->normalizeOrGenerate(
                $validated['meeting_url'],
                $targetCourseId
            );
        } elseif (blank($schedule->meeting_url)) {
            $validated['meeting_url'] = $this->jitsiMeetService->generateMeetingUrl($targetCourseId);
        }

        $schedule->update($validated);
        $schedule->load(['course', 'instructor.role']);

        return $this->successResponse(
            new ScheduleResource($schedule),
            'Jadwal mengajar berhasil diperbarui.'
        );
    }

    public function destroy(Request $request, Schedule $schedule): JsonResponse
    {
        if (! $this->isOwnerOrAdmin($request->user(), $schedule->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat menghapus jadwal milik Anda sendiri.', 403);
        }

        $schedule->delete();

        return $this->successResponse(
            null,
            'Jadwal mengajar berhasil dihapus.'
        );
    }
}
