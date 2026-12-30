<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\StoreCartItemRequest;
use App\Http\Requests\Api\V1\UpdateCartItemRequest;
use App\Http\Resources\Api\V1\CartItemResource;
use App\Http\Resources\Api\V1\CartResource;
use App\Models\Cart;
use App\Models\CartItem;
use App\Models\Course;
use App\Models\Enrollment;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CartController extends Controller
{
    use ApiResponses;

    public function show(Request $request): JsonResponse
    {
        $cart = Cart::firstOrCreate(['user_id' => $request->user()->id]);
        $cart->load(['items.course.category', 'items.course.instructor']);

        return $this->successResponse(
            data: new CartResource($cart),
            message: 'Keranjang belanja berhasil diambil.'
        );
    }

    public function storeItem(StoreCartItemRequest $request): JsonResponse
    {
        $user = $request->user();
        $courseId = (int) $request->validated('course_id');
        $course = Course::findOrFail($courseId);

        if (! $course->is_available || $course->status !== 'active') {
            return $this->errorResponse(
                "Kursus \"{$course->title}\" saat ini belum tersedia untuk ditambahkan ke keranjang.",
                422
            );
        }

        $isEnrolled = Enrollment::where('student_id', $user->id)
            ->where('course_id', $courseId)
            ->whereIn('status', ['active', 'completed'])
            ->exists();

        if ($isEnrolled) {
            return $this->errorResponse('Anda sudah memiliki kursus ini di Kursus Saya.', 422);
        }

        $cart = Cart::firstOrCreate(['user_id' => $user->id]);

        $exists = CartItem::where('cart_id', $cart->id)
            ->where('course_id', $courseId)
            ->exists();

        if ($exists) {
            return $this->errorResponse('Kursus sudah ada di dalam keranjang Anda.', 409);
        }

        $item = CartItem::create([
            'cart_id' => $cart->id,
            'course_id' => $courseId,
        ])->load(['course.category', 'course.instructor']);

        return $this->successResponse(
            data: new CartItemResource($item),
            message: 'Kursus berhasil ditambahkan ke keranjang.',
            status: 201
        );
    }

    public function updateItem(UpdateCartItemRequest $request, int $id): JsonResponse
    {
        $user = $request->user();
        $cartItem = CartItem::with('cart')->find($id);

        if (! $cartItem) {
            return $this->errorResponse('Item keranjang tidak ditemukan.', 404);
        }

        if ($cartItem->cart->user_id !== $user->id) {
            return $this->errorResponse('Anda tidak memiliki izin untuk mengubah item keranjang ini.', 403);
        }

        $newCourseId = (int) $request->validated('course_id');
        $course = Course::findOrFail($newCourseId);

        if (! $course->is_available || $course->status !== 'active') {
            return $this->errorResponse(
                "Kursus \"{$course->title}\" saat ini belum tersedia.",
                422
            );
        }

        $isEnrolled = Enrollment::where('student_id', $user->id)
            ->where('course_id', $newCourseId)
            ->whereIn('status', ['active', 'completed'])
            ->exists();

        if ($isEnrolled) {
            return $this->errorResponse('Anda sudah terdaftar pada kursus tujuan.', 422);
        }

        $duplicate = CartItem::where('cart_id', $cartItem->cart_id)
            ->where('course_id', $newCourseId)
            ->where('id', '!=', $cartItem->id)
            ->exists();

        if ($duplicate) {
            return $this->errorResponse('Kursus tujuan sudah ada di keranjang Anda.', 409);
        }

        $cartItem->update(['course_id' => $newCourseId]);
        $cartItem->load(['course.category', 'course.instructor']);

        return $this->successResponse(
            data: new CartItemResource($cartItem),
            message: 'Item keranjang berhasil diperbarui.'
        );
    }

    public function destroyItem(Request $request, int $id): JsonResponse
    {
        $cartItem = CartItem::with('cart')->find($id);

        if (! $cartItem) {
            return $this->errorResponse('Item keranjang tidak ditemukan.', 404);
        }

        if ($cartItem->cart->user_id !== $request->user()->id) {
            return $this->errorResponse('Anda tidak memiliki izin untuk menghapus item keranjang ini.', 403);
        }

        $cartItem->delete();

        return $this->successResponse(
            data: null,
            message: 'Item berhasil dihapus dari keranjang.'
        );
    }
}
