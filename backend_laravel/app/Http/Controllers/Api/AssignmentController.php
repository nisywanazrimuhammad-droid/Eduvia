<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreAssignmentRequest;
use App\Http\Requests\Api\StoreQuestionRequest;
use App\Http\Requests\Api\UpdateAssignmentRequest;
use App\Http\Requests\Api\UpdateQuestionRequest;
use App\Http\Resources\AssignmentResource;
use App\Http\Resources\QuestionResource;
use App\Models\Assignment;
use App\Models\Course;
use App\Models\Question;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AssignmentController extends Controller
{
    use ApiResponses;

    public function indexByCourse(Request $request, Course $course): JsonResponse
    {
        $user = $request->user();
        $canView = $this->isOwnerOrAdmin($user, $course->instructor_id)
            || $course->enrollments()->where('student_id', $user->id)->exists();

        if (! $canView) {
            return $this->errorResponse('Anda tidak memiliki akses ke daftar tugas kelas ini.', 403);
        }

        $query = $course->assignments()
            ->with(['questions'])
            ->withCount(['questions', 'submissions']);

        if ($request->filled('type') && $request->query('type') !== 'all') {
            $query->where('type', (string) $request->query('type'));
        }

        $assignments = $query->orderByDesc('created_at')->orderByDesc('id')->get();

        return $this->successResponse(
            AssignmentResource::collection($assignments),
            'Daftar tugas dan kuis kelas berhasil diambil.'
        );
    }

    public function show(Request $request, Assignment $assignment): JsonResponse
    {
        $assignment->loadMissing(['course', 'questions'])
            ->loadCount(['questions', 'submissions']);

        $user = $request->user();
        $canView = $this->isOwnerOrAdmin($user, $assignment->course->instructor_id)
            || $assignment->course->enrollments()->where('student_id', $user->id)->exists();

        if (! $canView) {
            return $this->errorResponse('Anda tidak memiliki akses ke detail tugas ini.', 403);
        }

        return $this->successResponse(
            new AssignmentResource($assignment),
            'Detail tugas/kuis berhasil diambil.'
        );
    }

    public function store(StoreAssignmentRequest $request, Course $course): JsonResponse
    {
        if (! $this->isOwnerOrAdmin($request->user(), $course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat membuat tugas pada kelas milik Anda sendiri.', 403);
        }

        $validated = $request->validated();

        $assignment = DB::transaction(function () use ($course, $validated) {
            $assignment = $course->assignments()->create([
                'title' => $validated['title'],
                'description' => $validated['description'] ?? null,
                'type' => $validated['type'],
                'deadline' => $validated['deadline'] ?? null,
                'max_points' => $validated['max_points'] ?? 100,
            ]);

            foreach ($validated['questions'] ?? [] as $questionData) {
                $assignment->questions()->create([
                    'question_text' => $questionData['question_text'],
                    'type' => $questionData['type'] ?? 'multiple_choice',
                    'options_json' => $questionData['options_json'] ?? [],
                    'correct_answer_index' => $questionData['correct_answer_index'] ?? 0,
                    'points' => $questionData['points'] ?? 25,
                ]);
            }

            return $assignment;
        });

        $course->loadMissing('enrollments.student');
        foreach ($course->enrollments as $enrollment) {
            $this->safeNotifyUser(
                $enrollment->student,
                'Tugas / Kuis Baru',
                "{$assignment->title} telah ditambahkan pada kelas {$course->title}.",
                'course',
                ['course_id' => $course->id, 'assignment_id' => $assignment->id]
            );
        }

        $assignment->load(['course', 'questions'])
            ->loadCount(['questions', 'submissions']);

        return $this->successResponse(
            new AssignmentResource($assignment),
            'Tugas/kuis berhasil dibuat.',
            201
        );
    }

    public function update(UpdateAssignmentRequest $request, Assignment $assignment): JsonResponse
    {
        $assignment->loadMissing('course');
        if (! $this->isOwnerOrAdmin($request->user(), $assignment->course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat mengubah tugas pada kelas milik Anda sendiri.', 403);
        }

        $assignment->update($request->validated());
        $assignment->load(['course', 'questions'])
            ->loadCount(['questions', 'submissions']);

        return $this->successResponse(
            new AssignmentResource($assignment),
            'Tugas/kuis berhasil diperbarui.'
        );
    }

    public function destroy(Request $request, Assignment $assignment): JsonResponse
    {
        $assignment->loadMissing('course');
        if (! $this->isOwnerOrAdmin($request->user(), $assignment->course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat menghapus tugas pada kelas milik Anda sendiri.', 403);
        }

        $assignment->delete();

        return $this->successResponse(
            null,
            'Tugas/kuis berhasil dihapus.'
        );
    }

    public function storeQuestion(StoreQuestionRequest $request, Assignment $assignment): JsonResponse
    {
        $assignment->loadMissing('course');
        if (! $this->isOwnerOrAdmin($request->user(), $assignment->course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat menambah soal ke tugas milik Anda sendiri.', 403);
        }

        $validated = $request->validated();
        $question = $assignment->questions()->create([
            'question_text' => $validated['question_text'],
            'type' => $validated['type'] ?? 'multiple_choice',
            'options_json' => $validated['options_json'] ?? [],
            'correct_answer_index' => $validated['correct_answer_index'] ?? 0,
            'points' => $validated['points'] ?? 25,
        ]);

        return $this->successResponse(
            new QuestionResource($question),
            'Soal berhasil ditambahkan.',
            201
        );
    }

    public function updateQuestion(UpdateQuestionRequest $request, Question $question): JsonResponse
    {
        $question->loadMissing('assignment.course');
        if (! $this->isOwnerOrAdmin($request->user(), $question->assignment->course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat mengubah soal pada kelas milik Anda sendiri.', 403);
        }

        $question->update($request->validated());

        return $this->successResponse(
            new QuestionResource($question->fresh()),
            'Soal berhasil diperbarui.'
        );
    }

    public function destroyQuestion(Request $request, Question $question): JsonResponse
    {
        $question->loadMissing('assignment.course');
        if (! $this->isOwnerOrAdmin($request->user(), $question->assignment->course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat menghapus soal pada kelas milik Anda sendiri.', 403);
        }

        $question->delete();

        return $this->successResponse(
            null,
            'Soal berhasil dihapus.'
        );
    }
}
