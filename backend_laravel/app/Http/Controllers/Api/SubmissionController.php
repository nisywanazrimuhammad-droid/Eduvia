<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\GradeSubmissionRequest;
use App\Http\Requests\Api\SubmitAssignmentRequest;
use App\Http\Resources\SubmissionResource;
use App\Models\Assignment;
use App\Models\Submission;
use App\Services\CourseMediaStorageService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class SubmissionController extends Controller
{
    use ApiResponses;

    public function indexByAssignment(Request $request, Assignment $assignment): JsonResponse
    {
        $assignment->loadMissing('course');
        if (! $this->isOwnerOrAdmin($request->user(), $assignment->course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat melihat pengumpulan tugas pada kelas milik Anda sendiri.', 403);
        }

        $query = $assignment->submissions()->with(['student.role', 'assignment']);

        if ($request->has('is_graded')) {
            $query->where('is_graded', $request->boolean('is_graded'));
        }

        $paginator = $query->orderByDesc('submitted_at')->orderByDesc('id')->paginate(
            $this->resolvePerPage($request, 20)
        );

        return $this->paginatedResponse(
            $paginator,
            SubmissionResource::collection($paginator->getCollection()),
            'Daftar pengumpulan tugas berhasil diambil.'
        );
    }

    public function submit(
        SubmitAssignmentRequest $request,
        Assignment $assignment,
        CourseMediaStorageService $mediaStorage
    ): JsonResponse {
        $user = $request->user();
        $assignment->loadMissing('course.instructor');

        $isEnrolled = $assignment->course->enrollments()
            ->where('student_id', $user->id)
            ->exists();

        if (! $isEnrolled && ! $user->hasRole('admin')) {
            return $this->errorResponse('Anda harus terdaftar di kelas ini untuk mengumpulkan tugas.', 403);
        }

        $validated = $request->validated();
        $isLate = $assignment->deadline !== null && now()->greaterThan($assignment->deadline);
        $fileUrl = $validated['file_url'] ?? null;
        $fileName = $validated['file_name'] ?? null;

        if ($request->hasFile('submission_file')) {
            $stored = $mediaStorage->storeSubmissionFile($request->file('submission_file'));
            $fileUrl = $stored['url'];
            $fileName = $fileName ?: $stored['file_name'];
        }

        $submission = Submission::query()->updateOrCreate(
            [
                'assignment_id' => $assignment->id,
                'student_id' => $user->id,
            ],
            [
                'answer_text' => $validated['answer_text'] ?? null,
                'file_url' => $fileUrl,
                'file_name' => $fileName,
                'is_submitted' => true,
                'is_late' => $isLate,
                'submitted_at' => now(),
            ]
        );

        $submission->load(['student.role', 'assignment']);

        $instructor = $assignment->course->instructor;
        if ($instructor && $instructor->notify_new_submission) {
            $this->safeNotifyUser(
                $instructor,
                'Pengumpulan Tugas Baru',
                "{$user->name} telah mengumpulkan {$assignment->title}.",
                'submission',
                [
                    'course_id' => $assignment->course_id,
                    'assignment_id' => $assignment->id,
                    'submission_id' => $submission->id,
                ]
            );
        }

        return $this->successResponse(
            new SubmissionResource($submission),
            'Tugas berhasil dikumpulkan.',
            201
        );
    }

    public function grade(GradeSubmissionRequest $request, Submission $submission): JsonResponse
    {
        $submission->loadMissing(['assignment.course', 'student.role']);

        if (! $this->isOwnerOrAdmin($request->user(), $submission->assignment->course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat menilai pengumpulan pada kelas milik Anda sendiri.', 403);
        }

        $validated = $request->validated();
        $maxPoints = (int) $submission->assignment->max_points;

        if ((int) $validated['grade'] > $maxPoints) {
            return $this->errorResponse(
                "Nilai tidak boleh melebihi skor maksimal tugas ({$maxPoints}).",
                422,
                ['grade' => ["Nilai maksimal untuk tugas ini adalah {$maxPoints}."]]
            );
        }

        $submission->update([
            'grade' => (int) $validated['grade'],
            'feedback' => $validated['feedback'] ?? null,
            'is_graded' => true,
            'graded_at' => now(),
        ]);

        $submission->refresh()->load(['student.role', 'assignment']);

        $this->safeNotifyUser(
            $submission->student,
            'Tugas Telah Dinilai',
            "Pengumpulan {$submission->assignment->title} mendapat nilai {$submission->grade}/{$maxPoints}.",
            'course',
            [
                'course_id' => $submission->assignment->course_id,
                'assignment_id' => $submission->assignment_id,
                'submission_id' => $submission->id,
            ]
        );

        return $this->successResponse(
            new SubmissionResource($submission),
            'Penilaian tugas berhasil disimpan.'
        );
    }
}
