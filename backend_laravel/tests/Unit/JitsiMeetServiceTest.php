<?php

namespace Tests\Unit;

use App\Services\JitsiMeetService;
use Tests\TestCase;

class JitsiMeetServiceTest extends TestCase
{
    public function test_generate_meeting_url_follows_expected_unique_format(): void
    {
        $service = new JitsiMeetService();

        $url1 = $service->generateMeetingUrl(42);
        $url2 = $service->generateMeetingUrl(42);

        $this->assertMatchesRegularExpression(
            '/^https:\/\/meet\.jit\.si\/EduVia-42-[A-Za-z0-9]{10}$/',
            $url1
        );
        $this->assertMatchesRegularExpression(
            '/^https:\/\/meet\.jit\.si\/EduVia-42-[A-Za-z0-9]{10}$/',
            $url2
        );
        $this->assertNotSame($url1, $url2);
    }

    public function test_normalize_or_generate_handles_empty_and_custom_urls(): void
    {
        $service = new JitsiMeetService();

        $autoFromNull = $service->normalizeOrGenerate(null, 7);
        $autoFromBlank = $service->normalizeOrGenerate('   ', 7);
        $custom = $service->normalizeOrGenerate('  https://meet.jit.si/EduVia-Custom-Room  ', 7);

        $this->assertStringStartsWith('https://meet.jit.si/EduVia-7-', $autoFromNull);
        $this->assertStringStartsWith('https://meet.jit.si/EduVia-7-', $autoFromBlank);
        $this->assertSame('https://meet.jit.si/EduVia-Custom-Room', $custom);
    }

    public function test_is_valid_meeting_url_validates_http_and_https_only(): void
    {
        $service = new JitsiMeetService();

        $this->assertTrue($service->isValidMeetingUrl('https://meet.jit.si/EduVia-1-AbCdEf1234'));
        $this->assertTrue($service->isValidMeetingUrl('http://localhost:8000/room'));
        $this->assertFalse($service->isValidMeetingUrl(null));
        $this->assertFalse($service->isValidMeetingUrl(''));
        $this->assertFalse($service->isValidMeetingUrl('javascript:alert(1)'));
        $this->assertFalse($service->isValidMeetingUrl('not-a-valid-url'));
    }
}
