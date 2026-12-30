<?php

namespace Tests\Unit;

use App\Services\YouTubeService;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class YouTubeServiceTest extends TestCase
{
    public function test_extract_video_id_supports_standard_short_embed_and_shorts_urls(): void
    {
        $service = new YouTubeService();

        $this->assertSame('UB1O30fR-EE', $service->extractVideoId('https://www.youtube.com/watch?v=UB1O30fR-EE'));
        $this->assertSame('1ukSR1GRtMU', $service->extractVideoId('https://youtu.be/1ukSR1GRtMU?t=12'));
        $this->assertSame('dQw4w9WgXcQ', $service->extractVideoId('https://www.youtube.com/shorts/dQw4w9WgXcQ'));
        $this->assertSame('dQw4w9WgXcQ', $service->extractVideoId('https://www.youtube.com/embed/dQw4w9WgXcQ?rel=0'));
        $this->assertSame('dQw4w9WgXcQ', $service->extractVideoId('https://www.youtube.com/live/dQw4w9WgXcQ'));
        $this->assertNull($service->extractVideoId('https://vimeo.com/123456'));
        $this->assertNull($service->extractVideoId('not-a-youtube-url'));
    }

    public function test_parse_iso8601_duration_and_build_urls(): void
    {
        $service = new YouTubeService();

        $this->assertSame(933, $service->parseIso8601Duration('PT15M33S'));
        $this->assertSame(3725, $service->parseIso8601Duration('PT1H2M5S'));
        $this->assertSame(0, $service->parseIso8601Duration('INVALID'));

        $this->assertSame(
            'https://www.youtube.com/embed/UB1O30fR-EE?playsinline=1&rel=0',
            $service->buildEmbedUrl('UB1O30fR-EE')
        );
        $this->assertSame(
            'https://img.youtube.com/vi/UB1O30fR-EE/hqdefault.jpg',
            $service->buildThumbnailUrl('UB1O30fR-EE')
        );
    }

    public function test_inspect_url_uses_youtube_data_api_v3_when_api_key_is_configured(): void
    {
        config(['services.youtube.api_key' => 'test-youtube-key']);

        Http::fake([
            'https://www.googleapis.com/youtube/v3/videos*' => Http::response([
                'items' => [
                    [
                        'snippet' => [
                            'title' => 'Tutorial Flutter State Management',
                            'channelTitle' => 'EduVia Channel',
                            'thumbnails' => [
                                'high' => [
                                    'url' => 'https://i.ytimg.com/vi/1ukSR1GRtMU/hqdefault.jpg',
                                ],
                            ],
                        ],
                        'contentDetails' => [
                            'duration' => 'PT18M45S',
                        ],
                    ],
                ],
            ], 200),
        ]);

        $service = new YouTubeService();
        $meta = $service->inspectUrl('https://youtu.be/1ukSR1GRtMU');

        $this->assertNotNull($meta);
        $this->assertSame('1ukSR1GRtMU', $meta['video_id']);
        $this->assertSame('youtube_data_api_v3', $meta['source']);
        $this->assertSame('Tutorial Flutter State Management', $meta['title']);
        $this->assertSame('EduVia Channel', $meta['channel_title']);
        $this->assertSame(1125, $meta['duration_seconds']);
        $this->assertSame('19 menit • YouTube', $meta['duration_label']);
    }
}
