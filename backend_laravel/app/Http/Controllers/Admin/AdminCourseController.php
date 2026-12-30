<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Course;
use App\Models\CourseCategory;
use App\Services\FcmService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class AdminCourseController extends Controller
{
    public function __construct(
        protected FcmService $fcmService
    ) {
    }

    /**
     * List courses with search, category, and publication status filters.
     */
    public function index(Request $request): View
    {
        $search = trim((string) $request->query('search', ''));
        $statusFilter = $this->normalizeStatus((string) $request->query('status', 'all'));
        $categoryId = (string) $request->query('category_id', '');

        $query = Course::query()
            ->with(['instructor', 'category'])
            ->withCount(['modules', 'enrollments', 'schedules']);

        if ($search !== '') {
            $query->where(function ($sub) use ($search) {
                $sub->where('title', 'like', "%{$search}%")
                    ->orWhere('code', 'like', "%{$search}%")
                    ->orWhere('location_name', 'like', "%{$search}%")
                    ->orWhereHas('instructor', fn ($iq) => $iq->where('name', 'like', "%{$search}%"));
            });
        }

        if ($statusFilter !== 'all' && in_array($statusFilter, ['active', 'draft', 'archived'], true)) {
            $query->where('status', $statusFilter);
        }

        if ($categoryId !== '' && ctype_digit($categoryId)) {
            $query->where('category_id', (int) $categoryId);
        }

        $courses = $query
            ->orderByDesc('updated_at')
            ->orderByDesc('id')
            ->paginate(15)
            ->withQueryString();

        $categories = CourseCategory::query()->orderBy('name')->get();

        return view('admin.courses.index', compact(
            'courses',
            'categories',
            'search',
            'statusFilter',
            'categoryId',
        ));
    }

    /**
     * Show full course details, modules, schedules, and enrolled students.
     */
    public function show(Course $course): View
    {
        $course->load([
            'instructor.role',
            'category',
            'modules',
            'schedules',
            'enrollments.student',
        ])->loadCount(['assignments', 'discussions', 'enrollments', 'modules', 'schedules']);

        return view('admin.courses.show', compact('course'));
    }

    /**
     * Update a course publication status (active/published, draft, or archived).
     */
    public function updateStatus(Request $request, Course $course): RedirectResponse
    {
        $normalized = $this->normalizeStatus((string) $request->input('status', ''));
        $request->merge(['status' => $normalized]);

        $validated = $request->validate([
            'status' => ['required', 'in:active,draft,archived'],
        ], [
            'status.in' => 'Status kursus harus berupa active (published), draft, atau archived.',
        ]);

        $oldStatus = $course->status;
        $newStatus = $validated['status'];
        $course->update([
            'status' => $newStatus,
            'is_available' => $newStatus === 'active',
        ]);

        $statusLabels = [
            'active' => 'Aktif / Published',
            'draft' => 'Draft',
            'archived' => 'Diarsipkan',
        ];

        if ($oldStatus !== $newStatus) {
            $course->loadMissing('instructor');
            $this->fcmService->safeSendToUser(
                user: $course->instructor,
                title: 'Status Kursus Diperbarui Admin',
                body: "Status kursus \"{$course->title}\" diubah menjadi {$statusLabels[$newStatus]}.",
                category: 'course',
                data: [
                    'course_id' => $course->id,
                    'status' => $newStatus,
                ]
            );
        }

        return back()->with('success', "Status kursus \"{$course->title}\" diperbarui menjadi {$statusLabels[$newStatus]}.");
    }

    /**
     * Delete a course record cleanly.
     */
    public function destroy(Course $course): RedirectResponse
    {
        $title = $course->title;
        $course->delete();

        return redirect()
            ->route('admin.courses.index')
            ->with('success', "Kursus \"{$title}\" berhasil dihapus.");
    }

    private function normalizeStatus(string $status): string
    {
        $value = strtolower(trim($status));

        return $value === 'published' ? 'active' : $value;
    }
}
