<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreEnrollmentRequest;
use App\Http\Requests\Api\UpdateEnrollmentRequest;
use App\Http\Resources\EnrollmentResource;
use App\Models\Course;
use App\Models\Enrollment;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class EnrollmentController extends Controller
{
    use ApiResponses;

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Enrollment::query()->with(['student.role', 'course']);

        if ($user->hasRole('admin')) {
            // Admin dapat melihat semua enrollment
        } elseif ($user->hasRole('instructor')) {
            $query->whereHas('course', fn ($q) => $q->where('instructor_id', $user->id));
        } else {
            $query->where('student_id', $user->id);
        }

        if ($request->filled('course_id')) {
            $query->where('course_id', $request->integer('course_id'));
        }

        if ($request->filled('status') && $request->query('status') !== 'all') {
            $query->where('status', (string) $request->query('status'));
        }

        if ($request->filled('search')) {
            $search = trim((string) $request->query('search'));
            $query->whereHas('student', function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                    ->orWhere('email', 'like', "%{$search}%")
                    ->orWhere('nip', 'like', "%{$search}%");
            });
        }

        $paginator = $query->orderByDesc('enrolled_at')->orderByDesc('id')->paginate(
            $this->resolvePerPage($request, 20)
        );

        return $this->paginatedResponse(
            $paginator,
            EnrollmentResource::collection($paginator->getCollection()),
            'Daftar peserta kelas berhasil diambil.'
        );
    }

    public function byCourse(Request $request, Course $course): JsonResponse
    {
        if (! $this->isOwnerOrAdmin($request->user(), $course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat melihat daftar siswa kelas milik Anda sendiri.', 403);
        }

        $paginator = $course->enrollments()
            ->with(['student.role', 'course'])
            ->orderByDesc('progress_percent')
            ->orderByDesc('id')
            ->paginate($this->resolvePerPage($request, 20));

        return $this->paginatedResponse(
            $paginator,
            EnrollmentResource::collection($paginator->getCollection()),
            'Daftar siswa kelas berhasil diambil.'
        );
    }

    public function store(StoreEnrollmentRequest $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();
        $course = Course::query()->with('instructor')->findOrFail($validated['course_id']);

        if ($course->status !== 'active') {
            return $this->errorResponse('Pendaftaran hanya tersedia untuk kelas yang berstatus active.', 422);
        }

        $studentId = $user->id;
        if (isset($validated['student_id']) && (int) $validated['student_id'] !== $user->id) {
            if (! $this->isOwnerOrAdmin($user, $course->instructor_id)) {
                return $this->errorResponse('Anda tidak memiliki izin mendaftarkan peserta lain ke kelas ini.', 403);
            }
            $studentId = (int) $validated['student_id'];
        }

        $alreadyEnrolled = Enrollment::query()
            ->where('course_id', $course->id)
            ->where('student_id', $studentId)
            ->exists();

        if ($alreadyEnrolled) {
            return $this->errorResponse('Peserta sudah terdaftar pada kelas ini.', 422);
        }

        $enrollment = Enrollment::query()->create([
            'course_id' => $course->id,
            'student_id' => $studentId,
            'progress_percent' => 0,
            'completed_modules' => 0,
            'status' => 'active',
            'enrolled_at' => now(),
        ]);

        $enrollment->load(['student.role', 'course']);

        if ($studentId !== $course->instructor_id) {
            $this->safeNotifyUser(
                $course->instructor,
                'Peserta Baru Bergabung',
                "{$enrollment->student?->name} resmi bergabung pada kelas {$course->title}.",
                'course',
                ['course_id' => $course->id, 'enrollment_id' => $enrollment->id]
            );
        }

        return $this->successResponse(
            new EnrollmentResource($enrollment),
            'Pendaftaran peserta ke kelas berhasil.',
            201
        );
    }

    public function show(Request $request, Enrollment $enrollment): JsonResponse
    {
        $enrollment->loadMissing(['course', 'student.role']);
        $user = $request->user();

        if (
            $enrollment->student_id !== $user->id &&
            ! $this->isOwnerOrAdmin($user, $enrollment->course->instructor_id)
        ) {
            return $this->errorResponse('Anda tidak memiliki akses ke data pendaftaran ini.', 403);
        }

        return $this->successResponse(
            new EnrollmentResource($enrollment),
            'Detail pendaftaran peserta berhasil diambil.'
        );
    }

    public function update(UpdateEnrollmentRequest $request, Enrollment $enrollment): JsonResponse
    {
        $enrollment->loadMissing(['course', 'student.role']);
        if (! $this->isOwnerOrAdmin($request->user(), $enrollment->course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat memperbarui progress siswa pada kelas milik Anda sendiri.', 403);
        }

        $validated = $request->validated();
        $issueCertificate = (bool) ($validated['issue_certificate'] ?? false);
        unset($validated['issue_certificate']);

        if (
            $issueCertificate ||
            ($validated['progress_percent'] ?? $enrollment->progress_percent) >= 100 ||
            ($validated['status'] ?? $enrollment->status) === 'completed'
        ) {
            $validated['progress_percent'] = $validated['progress_percent'] ?? 100;
            $validated['status'] = 'completed';
            $validated['completed_at'] = $enrollment->completed_at ?? now();
            if ($issueCertificate && ! $enrollment->certificate_code) {
                $validated['certificate_code'] = $this->generateCertificateCode($enrollment->id);
            }
        }

        $hadCertificate = (bool) $enrollment->certificate_code;
        $enrollment->update($validated);
        $enrollment->refresh()->load(['student.role', 'course']);

        if (! $hadCertificate && $enrollment->certificate_code) {
            $this->safeNotifyUser(
                $enrollment->student,
                'Sertifikat Kelulusan Terbit',
                "Selamat! Sertifikat untuk kelas {$enrollment->course->title} telah diterbitkan ({$enrollment->certificate_code}).",
                'course',
                ['course_id' => $enrollment->course_id, 'certificate_code' => $enrollment->certificate_code]
            );
        }

        return $this->successResponse(
            new EnrollmentResource($enrollment),
            'Data progress peserta berhasil diperbarui.'
        );
    }

    public function issueCertificate(Request $request, Enrollment $enrollment): JsonResponse
    {
        $enrollment->loadMissing(['course', 'student.role']);
        if (! $this->isOwnerOrAdmin($request->user(), $enrollment->course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat menerbitkan sertifikat pada kelas milik Anda sendiri.', 403);
        }

        $code = $enrollment->certificate_code ?? $this->generateCertificateCode($enrollment->id);
        $enrollment->update([
            'progress_percent' => 100,
            'status' => 'completed',
            'certificate_code' => $code,
            'completed_at' => $enrollment->completed_at ?? now(),
        ]);

        $enrollment->refresh()->load(['student.role', 'course']);

        $this->safeNotifyUser(
            $enrollment->student,
            'Sertifikat Kelulusan Diterbitkan',
            "Sertifikat kelas {$enrollment->course->title} sudah tersedia dengan kode {$code}.",
            'course',
            ['course_id' => $enrollment->course_id, 'certificate_code' => $code]
        );

        return $this->successResponse(
            new EnrollmentResource($enrollment),
            'Sertifikat peserta berhasil diterbitkan.'
        );
    }

    private function generateCertificateCode(int $enrollmentId): string
    {
        return sprintf(
            'EDUVIA-CERT-%s-%04d-%s',
            now()->format('Y'),
            $enrollmentId,
            strtoupper(Str::random(4))
        );
    }
}
