<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\SolveDiscussionRequest;
use App\Http\Requests\Api\StoreDiscussionCommentRequest;
use App\Http\Requests\Api\StoreDiscussionRequest;
use App\Http\Resources\DiscussionCommentResource;
use App\Http\Resources\DiscussionResource;
use App\Models\Course;
use App\Models\Discussion;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DiscussionController extends Controller
{
    use ApiResponses;

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Discussion::query()
            ->with(['user.role', 'answerer.role', 'course'])
            ->withCount('comments');

        if ($user->hasRole('admin')) {
            // Admin dapat melihat semua diskusi
        } elseif ($user->hasRole('instructor')) {
            $query->whereHas('course', fn ($q) => $q->where('instructor_id', $user->id));
        } else {
            $enrolledCourseIds = $user->enrollments()->pluck('course_id');
            $query->whereIn('course_id', $enrolledCourseIds);
        }

        if ($request->filled('course_id')) {
            $query->where('course_id', $request->integer('course_id'));
        }

        if ($request->has('is_answered')) {
            $query->where('is_answered', $request->boolean('is_answered'));
        }

        if ($request->filled('search')) {
            $search = trim((string) $request->query('search'));
            $query->where(function ($sub) use ($search) {
                $sub->where('question_title', 'like', "%{$search}%")
                    ->orWhere('question_body', 'like', "%{$search}%");
            });
        }

        $paginator = $query->orderByDesc('updated_at')->orderByDesc('id')->paginate(
            $this->resolvePerPage($request, 20)
        );

        return $this->paginatedResponse(
            $paginator,
            DiscussionResource::collection($paginator->getCollection()),
            'Daftar forum diskusi berhasil diambil.'
        );
    }

    public function indexByCourse(Request $request, Course $course): JsonResponse
    {
        if (! $this->canAccessCourse($request->user(), $course)) {
            return $this->errorResponse('Anda tidak memiliki akses ke forum diskusi kelas ini.', 403);
        }

        $query = $course->discussions()
            ->with(['user.role', 'answerer.role', 'course'])
            ->withCount('comments');

        if ($request->has('is_answered')) {
            $query->where('is_answered', $request->boolean('is_answered'));
        }

        $paginator = $query->orderByDesc('updated_at')->orderByDesc('id')->paginate(
            $this->resolvePerPage($request, 20)
        );

        return $this->paginatedResponse(
            $paginator,
            DiscussionResource::collection($paginator->getCollection()),
            'Daftar diskusi kelas berhasil diambil.'
        );
    }

    public function show(Request $request, Discussion $discussion): JsonResponse
    {
        $discussion->loadMissing([
            'course',
            'user.role',
            'answerer.role',
            'comments.user.role',
        ])->loadCount('comments');

        if (! $this->canAccessCourse($request->user(), $discussion->course)) {
            return $this->errorResponse('Anda tidak memiliki akses ke diskusi ini.', 403);
        }

        return $this->successResponse(
            new DiscussionResource($discussion),
            'Detail diskusi berhasil diambil.'
        );
    }

    public function store(StoreDiscussionRequest $request, Course $course): JsonResponse
    {
        $user = $request->user();
        if (! $this->canAccessCourse($user, $course)) {
            return $this->errorResponse('Anda tidak memiliki akses untuk membuat diskusi di kelas ini.', 403);
        }

        $course->loadMissing('instructor');
        $validated = $request->validated();

        $discussion = $course->discussions()->create([
            'user_id' => $user->id,
            'module_info' => $validated['module_info'] ?? 'Forum Umum',
            'question_title' => $validated['question_title'],
            'question_body' => $validated['question_body'],
            'attachment_name' => $validated['attachment_name'] ?? null,
            'is_answered' => false,
            'likes_count' => 0,
        ]);

        $discussion->load(['user.role', 'course'])->loadCount('comments');

        if (
            $course->instructor &&
            $course->instructor_id !== $user->id &&
            $course->instructor->notify_forum_discussion
        ) {
            $this->safeNotifyUser(
                $course->instructor,
                'Pertanyaan Forum Baru',
                "{$user->name} mengajukan pertanyaan di {$course->title}: {$discussion->question_title}",
                'discussion',
                ['course_id' => $course->id, 'discussion_id' => $discussion->id]
            );
        }

        return $this->successResponse(
            new DiscussionResource($discussion),
            'Topik diskusi berhasil dibuat.',
            201
        );
    }

    public function storeComment(
        StoreDiscussionCommentRequest $request,
        Discussion $discussion
    ): JsonResponse {
        $discussion->loadMissing(['course.instructor', 'user']);
        $user = $request->user();

        if (! $this->canAccessCourse($user, $discussion->course)) {
            return $this->errorResponse('Anda tidak memiliki akses untuk membalas diskusi ini.', 403);
        }

        $comment = $discussion->comments()->create([
            'user_id' => $user->id,
            'body' => $request->validated()['body'],
        ]);

        $comment->load('user.role');

        if ($discussion->user && $discussion->user_id !== $user->id) {
            $this->safeNotifyUser(
                $discussion->user,
                'Balasan Diskusi Baru',
                "{$user->name} membalas diskusi \"{$discussion->question_title}\".",
                'discussion',
                ['course_id' => $discussion->course_id, 'discussion_id' => $discussion->id]
            );
        }

        $instructor = $discussion->course->instructor;
        if (
            $instructor &&
            $instructor->id !== $user->id &&
            $instructor->id !== $discussion->user_id &&
            $instructor->notify_forum_discussion
        ) {
            $this->safeNotifyUser(
                $instructor,
                'Aktivitas Forum Diskusi',
                "{$user->name} menambahkan komentar pada diskusi kelas {$discussion->course->title}.",
                'discussion',
                ['course_id' => $discussion->course_id, 'discussion_id' => $discussion->id]
            );
        }

        return $this->successResponse(
            new DiscussionCommentResource($comment),
            'Komentar diskusi berhasil dikirim.',
            201
        );
    }

    public function solve(SolveDiscussionRequest $request, Discussion $discussion): JsonResponse
    {
        $discussion->loadMissing(['course', 'user']);
        $user = $request->user();

        if (! $this->isOwnerOrAdmin($user, $discussion->course->instructor_id)) {
            return $this->errorResponse('Hanya pengajar pemilik kelas yang dapat menandai solusi resmi.', 403);
        }

        $discussion->update([
            'is_answered' => true,
            'official_answer' => $request->validated()['official_answer'],
            'answered_by' => $user->id,
        ]);

        $discussion->refresh()->load([
            'user.role',
            'answerer.role',
            'course',
            'comments.user.role',
        ])->loadCount('comments');

        if ($discussion->user && $discussion->user_id !== $user->id) {
            $this->safeNotifyUser(
                $discussion->user,
                'Pertanyaan Anda Telah Dijawab',
                "{$user->name} memberikan jawaban resmi pada \"{$discussion->question_title}\".",
                'discussion',
                ['course_id' => $discussion->course_id, 'discussion_id' => $discussion->id]
            );
        }

        return $this->successResponse(
            new DiscussionResource($discussion),
            'Diskusi berhasil ditandai terjawab.'
        );
    }

    public function like(Request $request, Discussion $discussion): JsonResponse
    {
        $discussion->loadMissing('course');
        if (! $this->canAccessCourse($request->user(), $discussion->course)) {
            return $this->errorResponse('Anda tidak memiliki akses ke diskusi ini.', 403);
        }

        $discussion->increment('likes_count');
        $discussion->refresh()->load(['user.role', 'course'])->loadCount('comments');

        return $this->successResponse(
            new DiscussionResource($discussion),
            'Suka pada diskusi berhasil ditambahkan.'
        );
    }

    public function destroy(Request $request, Discussion $discussion): JsonResponse
    {
        $discussion->loadMissing('course');
        $user = $request->user();

        if (
            $discussion->user_id !== $user->id &&
            ! $this->isOwnerOrAdmin($user, $discussion->course->instructor_id)
        ) {
            return $this->errorResponse('Anda tidak memiliki izin menghapus diskusi ini.', 403);
        }

        $discussion->delete();

        return $this->successResponse(
            null,
            'Topik diskusi berhasil dihapus.'
        );
    }

    private function canAccessCourse(User $user, Course $course): bool
    {
        return $this->isOwnerOrAdmin($user, $course->instructor_id)
            || $course->enrollments()->where('student_id', $user->id)->exists();
    }
}
