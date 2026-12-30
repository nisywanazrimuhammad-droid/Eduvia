<?php

namespace Database\Seeders;

use App\Models\CourseCategory;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    /**
     * Seed course categories aligned with Flutter categories.
     */
    public function run(): void
    {
        $categories = [
            ['name' => 'Web', 'slug' => 'web', 'icon' => 'language'],
            ['name' => 'Mobile', 'slug' => 'mobile', 'icon' => 'phone_android'],
            ['name' => 'UI/UX', 'slug' => 'ui-ux', 'icon' => 'palette'],
            ['name' => 'Python', 'slug' => 'python', 'icon' => 'terminal'],
            ['name' => 'Basis Data', 'slug' => 'basis-data', 'icon' => 'storage'],
            ['name' => 'AI & Data', 'slug' => 'ai-data', 'icon' => 'psychology'],
        ];

        foreach ($categories as $category) {
            CourseCategory::query()->updateOrCreate(
                ['slug' => $category['slug']],
                [
                    'name' => $category['name'],
                    'icon' => $category['icon'],
                ]
            );
        }
    }
}
