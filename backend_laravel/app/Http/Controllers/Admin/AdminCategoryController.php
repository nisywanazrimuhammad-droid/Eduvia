<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\CourseCategory;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Illuminate\View\View;

class AdminCategoryController extends Controller
{
    /**
     * Display paginated list of course categories with search filter.
     */
    public function index(Request $request): View
    {
        $search = trim((string) $request->query('search', ''));

        $categories = CourseCategory::query()
            ->withCount('courses')
            ->when($search !== '', function ($query) use ($search) {
                $query->where(function ($sub) use ($search) {
                    $sub->where('name', 'like', "%{$search}%")
                        ->orWhere('slug', 'like', "%{$search}%");
                });
            })
            ->orderBy('name')
            ->paginate(15)
            ->withQueryString();

        return view('admin.categories.index', compact('categories', 'search'));
    }

    /**
     * Render create form for a new course category.
     */
    public function create(): View
    {
        return view('admin.categories.form', [
            'category' => new CourseCategory(),
        ]);
    }

    /**
     * Validate and store a new course category.
     */
    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'slug' => ['nullable', 'string', 'max:120', 'unique:course_categories,slug'],
            'icon' => ['nullable', 'string', 'max:60'],
        ], [
            'name.required' => 'Nama kategori wajib diisi.',
            'slug.unique' => 'Slug kategori sudah digunakan.',
        ]);

        CourseCategory::query()->create([
            'name' => trim($validated['name']),
            'slug' => $this->resolveUniqueSlug($validated['name'], $validated['slug'] ?? null),
            'icon' => filled($validated['icon'] ?? null) ? trim((string) $validated['icon']) : 'school',
        ]);

        return redirect()
            ->route('admin.categories.index')
            ->with('success', "Kategori \"{$validated['name']}\" berhasil ditambahkan.");
    }

    /**
     * Render edit form for an existing category.
     */
    public function edit(CourseCategory $category): View
    {
        return view('admin.categories.form', compact('category'));
    }

    /**
     * Validate and update an existing course category.
     */
    public function update(Request $request, CourseCategory $category): RedirectResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'slug' => [
                'nullable',
                'string',
                'max:120',
                Rule::unique('course_categories', 'slug')->ignore($category->id),
            ],
            'icon' => ['nullable', 'string', 'max:60'],
        ], [
            'name.required' => 'Nama kategori wajib diisi.',
            'slug.unique' => 'Slug kategori sudah digunakan.',
        ]);

        $category->update([
            'name' => trim($validated['name']),
            'slug' => $this->resolveUniqueSlug($validated['name'], $validated['slug'] ?? null, $category->id),
            'icon' => filled($validated['icon'] ?? null) ? trim((string) $validated['icon']) : 'school',
        ]);

        return redirect()
            ->route('admin.categories.index')
            ->with('success', "Kategori \"{$category->name}\" berhasil diperbarui.");
    }

    /**
     * Delete a course category (linked courses keep their data with null category_id).
     */
    public function destroy(CourseCategory $category): RedirectResponse
    {
        $name = $category->name;
        $category->delete();

        return redirect()
            ->route('admin.categories.index')
            ->with('success', "Kategori \"{$name}\" berhasil dihapus.");
    }

    private function resolveUniqueSlug(string $name, ?string $rawSlug, ?int $ignoreId = null): string
    {
        $base = Str::slug(filled($rawSlug) ? $rawSlug : $name);
        if ($base === '') {
            $base = 'kategori';
        }

        $candidate = $base;
        $suffix = 2;

        while (
            CourseCategory::query()
                ->where('slug', $candidate)
                ->when($ignoreId !== null, fn ($q) => $q->where('id', '!=', $ignoreId))
                ->exists()
        ) {
            $candidate = "{$base}-{$suffix}";
            $suffix++;
        }

        return $candidate;
    }
}
