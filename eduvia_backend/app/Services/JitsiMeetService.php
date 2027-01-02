<?php

namespace App\Services;

use Illuminate\Support\Str;

class JitsiMeetService
{
    public const DEFAULT_BASE_URL = 'https://meet.jit.si';

    public function generateMeetingUrl(int|string $courseId): string
    {
        $cleanCourseId = preg_replace('/[^A-Za-z0-9]/', '', (string) $courseId);
        if ($cleanCourseId === null || $cleanCourseId === '') {
            $cleanCourseId = '0';
        }

        return self::DEFAULT_BASE_URL."/EduVia-{$cleanCourseId}-".Str::random(10);
    }

    public function normalizeOrGenerate(?string $meetingUrl, int|string $courseId): string
    {
        $trimmed = trim((string) $meetingUrl);

        return $trimmed !== '' ? $trimmed : $this->generateMeetingUrl($courseId);
    }
}
