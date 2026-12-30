<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Question extends Model
{
    use HasFactory;

    protected $fillable = [
        'assignment_id',
        'question_text',
        'type',
        'options_json',
        'correct_answer_index',
        'points',
    ];

    protected function casts(): array
    {
        return [
            'options_json' => 'array',
            'correct_answer_index' => 'integer',
            'points' => 'integer',
        ];
    }

    public function assignment(): BelongsTo
    {
        return $this->belongsTo(Assignment::class);
    }
}
