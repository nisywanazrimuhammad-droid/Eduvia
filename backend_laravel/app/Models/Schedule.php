<?php

namespace App\Models;

use App\Services\JitsiMeetService;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Schedule extends Model
{
    use HasFactory;

    protected $fillable = [
        'course_id',
        'instructor_id',
        'title',
        'day_of_week',
        'start_time',
        'end_time',
        'room',
        'location_name',
        'address',
        'latitude',
        'longitude',
        'is_offline',
        'meeting_url',
    ];

    protected static function booted(): void
    {
        static::creating(function (Schedule $schedule): void {
            if (blank($schedule->meeting_url)) {
                $schedule->meeting_url = app(JitsiMeetService::class)->generateMeetingUrl(
                    $schedule->course_id ?? 0
                );
            }
        });
    }

    protected function casts(): array
    {
        return [
            'latitude' => 'float',
            'longitude' => 'float',
            'is_offline' => 'boolean',
        ];
    }

    public function course(): BelongsTo
    {
        return $this->belongsTo(Course::class);
    }

    public function instructor(): BelongsTo
    {
        return $this->belongsTo(User::class, 'instructor_id');
    }
}
