<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Str;

class Course extends Model
{
    use HasFactory;

    protected $fillable = [
        'instructor_id',
        'instructor_name',
        'category_id',
        'code',
        'title',
        'slug',
        'summary',
        'description',
        'price',
        'original_price',
        'thumbnail_url',
        'thumbnail_color',
        'thumbnail_color_end',
        'status',
        'semester',
        'room',
        'schedule_summary',
        'location_name',
        'latitude',
        'longitude',
        'rating_avg',
        'review_count',
        'student_count',
        'tag',
        'updated_label',
        'is_popular',
        'is_available',
    ];

    protected static function booted(): void
    {
        static::creating(function (Course $course): void {
            if (blank($course->slug)) {
                $baseSlug = Str::slug((string) $course->title) ?: 'course';
                $candidate = $baseSlug;
                if (static::query()->where('slug', $candidate)->exists()) {
                    $candidate = $baseSlug . '-' . strtolower(Str::random(5));
                }
                $course->slug = $candidate;
            }
        });
    }

    protected function casts(): array
    {
        return [
            'price' => 'float',
            'original_price' => 'float',
            'latitude' => 'float',
            'longitude' => 'float',
            'rating_avg' => 'float',
            'review_count' => 'integer',
            'student_count' => 'integer',
            'is_popular' => 'boolean',
            'is_available' => 'boolean',
        ];
    }

    public function instructor(): BelongsTo
    {
        return $this->belongsTo(User::class, 'instructor_id');
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(CourseCategory::class, 'category_id');
    }

    public function modules(): HasMany
    {
        return $this->hasMany(CourseModule::class)->orderBy('sort_order');
    }

    public function lessons(): HasMany
    {
        return $this->hasMany(CourseModule::class)->orderBy('sort_order');
    }

    public function schedules(): HasMany
    {
        return $this->hasMany(Schedule::class);
    }

    public function enrollments(): HasMany
    {
        return $this->hasMany(Enrollment::class);
    }

    public function assignments(): HasMany
    {
        return $this->hasMany(Assignment::class);
    }

    public function discussions(): HasMany
    {
        return $this->hasMany(Discussion::class);
    }

    public function messages(): HasMany
    {
        return $this->hasMany(Message::class);
    }

    public function transactions(): HasMany
    {
        return $this->hasMany(Transaction::class);
    }
}
