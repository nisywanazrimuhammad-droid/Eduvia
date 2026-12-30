<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class ShippingService
{
    /**
     * Cek ongkos kirim via RajaOngkir API jika API key tersedia,
     * atau kembalikan simulasi tarif realistis (is_sandbox_mock: true) untuk demo lokal.
     */
    public function checkOngkir(array $validated): array
    {
        $courier = strtolower($validated['courier']);
        $weight = (int) ($validated['weight'] ?? 500);
        $destinationCityId = $validated['destination_city_id'] ?? null;
        $destinationCityName = trim((string) ($validated['destination_city_name'] ?? 'Tujuan'));

        $apiKey = (string) config('services.rajaongkir.api_key');
        $originCityId = (string) config('services.rajaongkir.origin_city_id', '151');
        $baseUrl = rtrim((string) config('services.rajaongkir.base_url', 'https://api.rajaongkir.com/starter'), '/');

        if ($apiKey !== '' && ! empty($destinationCityId)) {
            try {
                $response = Http::withHeaders(['key' => $apiKey])
                    ->timeout(10)
                    ->asForm()
                    ->post("{$baseUrl}/cost", [
                        'origin' => $originCityId,
                        'destination' => (string) $destinationCityId,
                        'weight' => $weight,
                        'courier' => $courier,
                    ]);

                if ($response->successful()) {
                    $results = $response->json('rajaongkir.results.0.costs', []);
                    if (is_array($results) && $results !== []) {
                        $services = collect($results)->map(function ($item) use ($courier) {
                            $cost = (float) ($item['cost'][0]['value'] ?? 0);
                            return [
                                'courier' => strtoupper($courier),
                                'service' => $item['service'] ?? 'REG',
                                'description' => $item['description'] ?? '',
                                'cost' => $cost,
                                'cost_formatted' => 'Rp. ' . number_format($cost, 0, ',', '.'),
                                'etd' => ($item['cost'][0]['etd'] ?? '2-3') . ' hari',
                            ];
                        })->values()->all();

                        return [
                            'is_sandbox_mock' => false,
                            'origin_city_id' => $originCityId,
                            'destination_city' => $destinationCityName,
                            'weight_grams' => $weight,
                            'courier' => strtoupper($courier),
                            'services' => $services,
                        ];
                    }
                }
            } catch (\Throwable $e) {
                Log::warning('RajaOngkir request failed, falling back to simulation.', [
                    'error' => $e->getMessage(),
                ]);
            }
        }

        // Fallback tarif simulasi realistis berbasis berat & kota
        $kgMultiplier = max(1, (int) ceil($weight / 1000));
        $cityOffset = (crc32(strtolower($destinationCityName)) % 5) * 2000;

        $catalog = match ($courier) {
            'pos' => [
                ['service' => 'Pos Reguler', 'description' => 'Layanan Paket Pos Reguler', 'base' => 11000, 'etd' => '3-5 hari'],
                ['service' => 'Pos Nextday', 'description' => 'Layanan Paket Kilat Khusus', 'base' => 21000, 'etd' => '1-2 hari'],
            ],
            'tiki' => [
                ['service' => 'ECO', 'description' => 'Economy Service', 'base' => 12000, 'etd' => '4-6 hari'],
                ['service' => 'REG', 'description' => 'Regular Service', 'base' => 16000, 'etd' => '2-3 hari'],
                ['service' => 'ONS', 'description' => 'Over Night Service', 'base' => 28000, 'etd' => '1 hari'],
            ],
            default => [
                ['service' => 'OKE', 'description' => 'Ongkos Kirim Ekonomis', 'base' => 13000, 'etd' => '3-5 hari'],
                ['service' => 'REG', 'description' => 'Layanan Reguler', 'base' => 17000, 'etd' => '2-3 hari'],
                ['service' => 'YES', 'description' => 'Yakin Esok Sampai', 'base' => 30000, 'etd' => '1 hari'],
            ],
        };

        $services = collect($catalog)->map(function ($row) use ($courier, $kgMultiplier, $cityOffset) {
            $cost = (float) (($row['base'] + $cityOffset) * $kgMultiplier);
            return [
                'courier' => strtoupper($courier),
                'service' => $row['service'],
                'description' => $row['description'],
                'cost' => $cost,
                'cost_formatted' => 'Rp. ' . number_format($cost, 0, ',', '.'),
                'etd' => $row['etd'],
            ];
        })->values()->all();

        return [
            'is_sandbox_mock' => true,
            'origin_city_id' => $originCityId,
            'destination_city' => $destinationCityName,
            'weight_grams' => $weight,
            'courier' => strtoupper($courier),
            'services' => $services,
        ];
    }
}
