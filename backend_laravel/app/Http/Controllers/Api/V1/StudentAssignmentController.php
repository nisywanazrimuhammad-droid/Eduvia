<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Resources\AssignmentResource;
use App\Models\Assignment;
use App\Models\Course;
use App\Models\Enrollment;
use App\Models\Submission;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class StudentAssignmentController extends Controller
{
    use ApiResponses;

    public function indexByCourse(Request $request, int $id): JsonResponse
    {
        $course = Course::find($id);
        if (! $course) {
            return $this->errorResponse('Kursus tidak ditemukan.', 404);
        }

        if (! $this->hasActiveEnrollment($request->user()->id, $course->id)) {
            return $this->errorResponse(
                'Anda harus memiliki enrollment aktif pada kursus ini untuk mengakses tugas dan kuis.',
                403
            );
        }

        $assignments = $course->assignments()
            ->with(['questions'])
            ->withCount(['questions', 'submissions'])
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->get();

        $mySubmissions = Submission::query()
            ->where('student_id', $request->user()->id)
            ->whereIn('assignment_id', $assignments->pluck('id'))
            ->get()
            ->keyBy('assignment_id');

        foreach ($assignments as $assignment) {
            $assignment->setRelation('mySubmission', $mySubmissions->get($assignment->id));
        }

        return $this->successResponse(
            data: AssignmentResource::collection($assignments),
            message: 'Daftar tugas dan kuis kursus berhasil diambil.'
        );
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $assignment = Assignment::with(['course', 'questions'])
            ->withCount(['questions', 'submissions'])
            ->find($id);

        if (! $assignment || ! $assignment->course) {
            return $this->errorResponse('Tugas atau kuis tidak ditemukan.', 404);
        }

        if (! $this->hasActiveEnrollment($request->user()->id, $assignment->course_id)) {
            return $this->errorResponse(
                'Anda harus memiliki enrollment aktif pada kursus ini untuk melihat detail tugas.',
                403
            );
        }

        $mySubmission = Submission::query()
            ->where('assignment_id', $assignment->id)
            ->where('student_id', $request->user()->id)
            ->first();

        $assignment->setRelation('mySubmission', $mySubmission);

        return $this->successResponse(
            data: new AssignmentResource($assignment),
            message: 'Detail tugas/kuis berhasil diambil.'
        );
    }

    private function hasActiveEnrollment(int $userId, int $courseId): bool
    {
        return Enrollment::query()
            ->where('student_id', $userId)
            ->where('course_id', $courseId)
            ->whereIn('status', ['active', 'completed'])
            ->exists();
    }
}
