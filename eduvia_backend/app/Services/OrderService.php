<?php

namespace App\Services;

use App\Models\Cart;
use App\Models\Course;
use App\Models\Enrollment;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Payment;
use App\Models\User;
use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class OrderService
{
    public function createOrder(User $user, array $validated): Order
    {
        return DB::transaction(function () use ($user, $validated) {
            $fromCart = (bool) ($validated['from_cart'] ?? false);

            if ($fromCart) {
                $cart = Cart::with('items')->where('user_id', $user->id)->first();
                $courseIds = $cart ? $cart->items->pluck('course_id')->unique()->values()->all() : [];
            } else {
                $courseIds = collect($validated['course_ids'] ?? [])->map(fn ($id) => (int) $id)->unique()->values()->all();
            }

            if ($courseIds === []) {
                $this->abortJson('Tidak ada kursus yang dipilih untuk membuat pesanan.', 422);
            }

            sort($courseIds);

            $courses = Course::whereIn('id', $courseIds)->get()->keyBy('id');

            if ($courses->count() !== count($courseIds)) {
                $this->abortJson('Sebagian kursus yang dipilih tidak ditemukan.', 404);
            }

            foreach ($courses as $course) {
                if (! $course->is_available) {
                    $this->abortJson("Kursus \"{$course->title}\" saat ini belum tersedia untuk dibeli.", 422);
                }
            }

            $alreadyEnrolled = Enrollment::where('user_id', $user->id)
                ->whereIn('course_id', $courseIds)
                ->whereIn('status', ['active', 'completed'])
                ->exists();

            if ($alreadyEnrolled) {
                $this->abortJson('Anda sudah terdaftar pada salah satu kursus yang dipilih.', 422);
            }

            // Cegah pembuatan pesanan ganda untuk kombinasi kursus yang sama jika masih berstatus pending
            $pendingOrders = Order::with('items')
                ->where('user_id', $user->id)
                ->where('status', 'pending')
                ->lockForUpdate()
                ->get();

            foreach ($pendingOrders as $pendingOrder) {
                $existingCourseIds = $pendingOrder->items->pluck('course_id')->map(fn ($id) => (int) $id)->sort()->values()->all();
                if ($existingCourseIds === $courseIds) {
                    $this->abortJson(
                        'Pesanan untuk kursus yang sama masih berstatus menunggu pembayaran.',
                        409,
                        ['existing_order_id' => $pendingOrder->id, 'order_code' => $pendingOrder->order_code]
                    );
                }
            }

            // Hitung total strictly dari database (bukan dari request client)
            $totalAmount = $courses->sum(fn (Course $course) => (float) $course->price);

            $order = Order::create([
                'user_id' => $user->id,
                'order_code' => 'EDV-' . now()->format('Ymd') . '-' . strtoupper(Str::random(6)),
                'total_amount' => $totalAmount,
                'status' => 'pending',
                'notes' => $validated['notes'] ?? null,
            ]);

            foreach ($courseIds as $courseId) {
                /** @var Course $course */
                $course = $courses->get($courseId);
                OrderItem::create([
                    'order_id' => $order->id,
                    'course_id' => $course->id,
                    'course_title' => $course->title,
                    'price' => $course->price,
                ]);
            }

            if (! empty($validated['payment_method'])) {
                Payment::create([
                    'order_id' => $order->id,
                    'user_id' => $user->id,
                    'payment_reference' => 'PAY-' . now()->format('Ymd') . '-' . strtoupper(Str::random(8)),
                    'payment_method' => $validated['payment_method'],
                    'amount' => $totalAmount,
                    'status' => 'pending',
                    'paid_at' => null,
                ]);
            }

            // Bersihkan item yang sudah dipesan dari keranjang user
            $userCart = Cart::where('user_id', $user->id)->first();
            if ($userCart) {
                $userCart->items()->whereIn('course_id', $courseIds)->delete();
            }

            return $order->load(['items.course', 'payments']);
        });
    }

    private function abortJson(string $message, int $status, mixed $errors = null): never
    {
        $payload = [
            'success' => false,
            'message' => $message,
        ];
        if ($errors !== null) {
            $payload['errors'] = $errors;
        }

        throw new HttpResponseException(response()->json($payload, $status));
    }
}
