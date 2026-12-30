<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;

class YouTubeService
{
    public function extractVideoId(?string $url): ?string
    {
        if ($url === null) {
            return null;
        }

        $trimmed = trim($url);
        if ($trimmed === '') {
            return null;
        }

        if (preg_match('/^[A-Za-z0-9_-]{11}$/', $trimmed) === 1) {
            return $trimmed;
        }

        $parts = parse_url($trimmed);
        if ($parts === false || empty($parts['host'])) {
            return null;
        }

        $host = strtolower($parts['host']);
        $host = preg_replace('/^www\./', '', $host);

        if ($host === 'youtu.be') {
            $segment = trim((string) ($parts['path'] ?? ''), '/');
            $candidate = explode('/', $segment)[0] ?? '';

            return preg_match('/^[A-Za-z0-9_-]{11}$/', $candidate) === 1 ? $candidate : null;
        }

        if (in_array($host, ['youtube.com', 'm.youtube.com', 'youtube-nocookie.com'], true)) {
            $path = trim((string) ($parts['path'] ?? ''), '/');

            if ($path === 'watch' && ! empty($parts['query'])) {
                parse_str($parts['query'], $query);
                $v = (string) ($query['v'] ?? '');

                return preg_match('/^[A-Za-z0-9_-]{11}$/', $v) === 1 ? $v : null;
            }

            $segments = $path === '' ? [] : explode('/', $path);
            if (count($segments) >= 2 && in_array($segments[0], ['embed', 'shorts', 'live', 'v'], true)) {
                $candidate = $segments[1];

                return preg_match('/^[A-Za-z0-9_-]{11}$/', $candidate) === 1 ? $candidate : null;
            }
        }

        return null;
    }

    public function buildWatchUrl(string $videoId): string
    {
        return "https://www.youtube.com/watch?v={$videoId}";
    }

    public function buildEmbedUrl(string $videoId): string
    {
        return "https://www.youtube.com/embed/{$videoId}?playsinline=1&rel=0";
    }

    public function buildThumbnailUrl(string $videoId): string
    {
        return "https://img.youtube.com/vi/{$videoId}/hqdefault.jpg";
    }

    public function parseIso8601Duration(?string $iso): int
    {
        if ($iso === null || trim($iso) === '') {
            return 0;
        }

        if (preg_match('/^PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?$/i', trim($iso), $matches) !== 1) {
            return 0;
        }

        $hours = (int) ($matches[1] ?? 0);
        $minutes = (int) ($matches[2] ?? 0);
        $seconds = (int) ($matches[3] ?? 0);

        return ($hours * 3600) + ($minutes * 60) + $seconds;
    }

    public function formatDurationLabel(int $durationSeconds): ?string
    {
        if ($durationSeconds <= 0) {
            return null;
        }

        $minutes = max(1, (int) ceil($durationSeconds / 60));

        return "{$minutes} menit • YouTube";
    }

    /**
     * Inspect a YouTube URL, resolving video ID, embed URL, thumbnail URL,
     * and optional title/duration metadata via YouTube Data API v3 or oEmbed.
     *
     * @return array<string, mixed>|null
     */
    public function inspectUrl(?string $url, bool $fetchMetadata = true): ?array
    {
        $videoId = $this->extractVideoId($url);
        if ($videoId === null) {
            return null;
        }

        $result = [
            'video_id' => $videoId,
            'watch_url' => $this->buildWatchUrl($videoId),
            'embed_url' => $this->buildEmbedUrl($videoId),
            'thumbnail_url' => $this->buildThumbnailUrl($videoId),
            'title' => null,
            'channel_title' => null,
            'duration_seconds' => 0,
            'duration_label' => null,
            'source' => 'url_parser',
        ];

        if (! $fetchMetadata) {
            return $result;
        }

        $apiKey = trim((string) config('services.youtube.api_key', ''));
        if ($apiKey !== '') {
            try {
                $response = Http::acceptJson()
                    ->timeout(8)
                    ->get('https://www.googleapis.com/youtube/v3/videos', [
                        'part' => 'snippet,contentDetails',
                        'id' => $videoId,
                        'key' => $apiKey,
                    ]);

                if ($response->successful()) {
                    $item = $response->json('items.0');
                    if (is_array($item)) {
                        $snippet = $item['snippet'] ?? [];
                        $contentDetails = $item['contentDetails'] ?? [];
                        $durationSeconds = $this->parseIso8601Duration($contentDetails['duration'] ?? null);
                        $thumbnails = $snippet['thumbnails'] ?? [];
                        $bestThumb = $thumbnails['high']['url']
                            ?? $thumbnails['medium']['url']
                            ?? $thumbnails['default']['url']
                            ?? $result['thumbnail_url'];

                        $result['title'] = $snippet['title'] ?? null;
                        $result['channel_title'] = $snippet['channelTitle'] ?? null;
                        $result['thumbnail_url'] = $bestThumb;
                        $result['duration_seconds'] = $durationSeconds;
                        $result['duration_label'] = $this->formatDurationLabel($durationSeconds);
                        $result['source'] = 'youtube_data_api_v3';

                        return $result;
                    }
                }
            } catch (\Throwable) {
                // Fallback safely when offline or quota exceeded.
            }
        }

        try {
            $oembedResponse = Http::acceptJson()
                ->timeout(6)
                ->get('https://www.youtube.com/oembed', [
                    'url' => $result['watch_url'],
                    'format' => 'json',
                ]);

            if ($oembedResponse->successful()) {
                $payload = $oembedResponse->json();
                if (is_array($payload)) {
                    $result['title'] = $payload['title'] ?? $result['title'];
                    $result['channel_title'] = $payload['author_name'] ?? $result['channel_title'];
                    $result['thumbnail_url'] = $payload['thumbnail_url'] ?? $result['thumbnail_url'];
                    $result['source'] = 'youtube_oembed';
                }
            }
        } catch (\Throwable) {
            // Keep URL parser metadata cleanly.
        }

        return $result;
    }
}
