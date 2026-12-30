<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\CheckOngkirRequest;
use App\Services\ShippingService;
use Illuminate\Http\JsonResponse;

class ShippingController extends Controller
{
    use ApiResponses;

    public function checkOngkir(CheckOngkirRequest $request, ShippingService $shippingService): JsonResponse
    {
        $result = $shippingService->checkOngkir($request->validated());

        return $this->successResponse(
            data: $result,
            message: 'Estimasi ongkos kirim berhasil diambil.'
        );
    }
}
