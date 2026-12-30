<?php

namespace App\Services;

use Illuminate\Support\Str;

class JitsiMeetService
{
    public const DEFAULT_BASE_URL = 'https://meet.jit.si';

    /**
     * Generate a unique, URL-safe Jitsi Meet room link for a course schedule.
     * Format: https://meet.jit.si/EduVia-{course_id}-{random_string}
     */
    public function generateMeetingUrl(int|string $courseId): string
    {
        $cleanCourseId = preg_replace('/[^A-Za-z0-9]/', '', (string) $courseId);
        if ($cleanCourseId === null || $cleanCourseId === '') {
            $cleanCourseId = '0';
        }

        $randomCode = Str::random(10);

        return self::DEFAULT_BASE_URL . "/EduVia-{$cleanCourseId}-{$randomCode}";
    }

    /**
     * Use the provided valid URL or automatically generate a new Jitsi Meet URL.
     */
    public function normalizeOrGenerate(?string $meetingUrl, int|string $courseId): string
    {
        $trimmed = trim((string) $meetingUrl);
        if ($trimmed === '') {
            return $this->generateMeetingUrl($courseId);
        }

        return $trimmed;
    }

    /**
     * Validate that a meeting URL is a well-formed http/https URL.
     */
    public function isValidMeetingUrl(?string $meetingUrl): bool
    {
        $trimmed = trim((string) $meetingUrl);
        if ($trimmed === '' || filter_var($trimmed, FILTER_VALIDATE_URL) === false) {
            return false;
        }

        $scheme = strtolower((string) parse_url($trimmed, PHP_URL_SCHEME));

        return in_array($scheme, ['http', 'https'], true);
    }
}
