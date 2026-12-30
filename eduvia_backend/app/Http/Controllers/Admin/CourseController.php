<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Category;
use App\Models\Course;
use App\Models\Lesson;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\View\View;

class CourseController extends Controller
{
    public function index(): View
    {
        $courses = Course::with('category')
            ->withCount('lessons')
            ->latest('id')
            ->paginate(15);

        $categories = Category::where('is_active', true)->orderBy('id')->get();

        return view('admin.courses.index', compact('courses', 'categories'));
    }

    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'category_id' => ['required', 'integer', 'exists:categories,id'],
            'title' => ['required', 'string', 'max:200'],
            'instructor' => ['required', 'string', 'max:150'],
            'summary' => ['nullable', 'string'],
            'description' => ['required', 'string'],
            'price' => ['required', 'numeric', 'min:0'],
            'original_price' => ['nullable', 'numeric', 'min:0'],
            'thumbnail' => ['nullable', 'string', 'max:255'],
            'is_popular' => ['nullable', 'boolean'],
            'is_available' => ['nullable', 'boolean'],
        ]);

        $baseSlug = Str::slug($validated['title']);
        $slug = Course::withTrashed()->where('slug', $baseSlug)->exists()
            ? $baseSlug . '-' . strtolower(Str::random(4))
            : $baseSlug;

        Course::create([
            'category_id' => $validated['category_id'],
            'title' => $validated['title'],
            'slug' => $slug,
            'instructor' => $validated['instructor'],
            'summary' => $validated['summary'] ?? null,
            'description' => $validated['description'],
            'price' => $validated['price'],
            'original_price' => $validated['original_price'] ?? null,
            'thumbnail' => $validated['thumbnail'] ?? 'assets/images/course_flutter.png',
            'updated_label' => 'Update ' . now()->format('d M Y'),
            'is_popular' => $request->boolean('is_popular'),
            'is_available' => $request->boolean('is_available'),
        ]);

        return back()->with('success', 'Kursus baru berhasil ditambahkan.');
    }

    public function update(Request $request, int $id): RedirectResponse
    {
        $course = Course::findOrFail($id);

        $validated = $request->validate([
            'category_id' => ['required', 'integer', 'exists:categories,id'],
            'title' => ['required', 'string', 'max:200'],
            'instructor' => ['required', 'string', 'max:150'],
            'summary' => ['nullable', 'string'],
            'description' => ['required', 'string'],
            'price' => ['required', 'numeric', 'min:0'],
            'original_price' => ['nullable', 'numeric', 'min:0'],
            'thumbnail' => ['nullable', 'string', 'max:255'],
        ]);

        $course->update([
            'category_id' => $validated['category_id'],
            'title' => $validated['title'],
            'instructor' => $validated['instructor'],
            'summary' => $validated['summary'] ?? null,
            'description' => $validated['description'],
            'price' => $validated['price'],
            'original_price' => $validated['original_price'] ?? null,
            'thumbnail' => $validated['thumbnail'] ?? $course->thumbnail,
            'is_popular' => $request->boolean('is_popular'),
            'is_available' => $request->boolean('is_available'),
        ]);

        return back()->with('success', "Kursus \"{$course->title}\" berhasil diperbarui.");
    }

    public function destroy(int $id): RedirectResponse
    {
        $course = Course::findOrFail($id);
        $course->delete();

        return back()->with('success', "Kursus \"{$course->title}\" berhasil diarsipkan.");
    }

    public function lessonsIndex(int $id): View
    {
        $course = Course::with(['category', 'lessons' => fn ($q) => $q->orderBy('order_index')])
            ->findOrFail($id);

        return view('admin.courses.lessons', compact('course'));
    }

    public function lessonsStore(Request $request, int $id): RedirectResponse
    {
        $course = Course::findOrFail($id);

        $validated = $request->validate([
            'title' => ['required', 'string', 'max:200'],
            'description' => ['nullable', 'string'],
            'video_url' => ['nullable', 'string', 'max:255'],
            'duration_seconds' => ['nullable', 'integer', 'min:0'],
            'order_index' => ['required', 'integer', 'min:1'],
        ]);

        Lesson::create([
            'course_id' => $course->id,
            'title' => $validated['title'],
            'description' => $validated['description'] ?? null,
            'video_url' => $validated['video_url'] ?? null,
            'duration_seconds' => (int) ($validated['duration_seconds'] ?? 0),
            'order_index' => (int) $validated['order_index'],
            'is_preview' => $request->boolean('is_preview'),
            'is_published' => $request->boolean('is_published', true),
        ]);

        return back()->with('success', 'Materi video berhasil ditambahkan.');
    }

    public function lessonsUpdate(Request $request, int $id): RedirectResponse
    {
        $lesson = Lesson::findOrFail($id);

        $validated = $request->validate([
            'title' => ['required', 'string', 'max:200'],
            'description' => ['nullable', 'string'],
            'video_url' => ['nullable', 'string', 'max:255'],
            'duration_seconds' => ['nullable', 'integer', 'min:0'],
            'order_index' => ['required', 'integer', 'min:1'],
        ]);

        $lesson->update([
            'title' => $validated['title'],
            'description' => $validated['description'] ?? null,
            'video_url' => $validated['video_url'] ?? null,
            'duration_seconds' => (int) ($validated['duration_seconds'] ?? 0),
            'order_index' => (int) $validated['order_index'],
            'is_preview' => $request->boolean('is_preview'),
            'is_published' => $request->boolean('is_published'),
        ]);

        return back()->with('success', "Materi \"{$lesson->title}\" berhasil diperbarui.");
    }

    public function lessonsDestroy(int $id): RedirectResponse
    {
        $lesson = Lesson::findOrFail($id);
        $lesson->delete();

        return back()->with('success', "Materi \"{$lesson->title}\" berhasil dihapus.");
    }
}
