<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Discussion extends Model
{
    use HasFactory;

    protected $fillable = [
        'course_id',
        'user_id',
        'module_info',
        'question_title',
        'question_body',
        'attachment_name',
        'is_answered',
        'official_answer',
        'answered_by',
        'likes_count',
    ];

    protected function casts(): array
    {
        return [
            'is_answered' => 'boolean',
            'likes_count' => 'integer',
        ];
    }

    public function course(): BelongsTo
    {
        return $this->belongsTo(Course::class);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function answerer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'answered_by');
    }

    public function comments(): HasMany
    {
        return $this->hasMany(DiscussionComment::class);
    }
}
