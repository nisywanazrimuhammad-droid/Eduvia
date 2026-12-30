<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\CartController;
use App\Http\Controllers\Api\V1\CategoryController;
use App\Http\Controllers\Api\V1\CourseController;
use App\Http\Controllers\Api\V1\LearningProgressController;
use App\Http\Controllers\Api\V1\LessonController;
use App\Http\Controllers\Api\V1\MidtransPaymentController;
use App\Http\Controllers\Api\V1\MyCourseController;
use App\Http\Controllers\Api\V1\NotificationController;
use App\Http\Controllers\Api\V1\OrderController;
use App\Http\Controllers\Api\V1\ShippingController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->middleware('throttle:api')->group(function () {
    // Public catalog endpoints
    Route::get('/categories', [CategoryController::class, 'index']);
    Route::get('/courses/search', [CourseController::class, 'search']);
    Route::get('/courses', [CourseController::class, 'index']);
    Route::get('/courses/{id}', [CourseController::class, 'show'])->whereNumber('id');

    // Firebase sync & Midtrans webhook
    Route::post('/auth/firebase-sync', [AuthController::class, 'firebaseSync']);
    Route::post('/payments/midtrans/callback', [MidtransPaymentController::class, 'callback']);

    // Protected API endpoints (Laravel Sanctum + active user check)
    Route::middleware(['auth:sanctum', 'active'])->group(function () {
        // Auth & Profile
        Route::get('/auth/me', [AuthController::class, 'me']);
        Route::put('/profile', [AuthController::class, 'updateProfile']);
        Route::post('/auth/logout', [AuthController::class, 'logout']);

        // Learning materials (enforces enrollment for paid lessons)
        Route::get('/courses/{id}/lessons', [LessonController::class, 'indexByCourse'])->whereNumber('id');
        Route::get('/lessons/{id}', [LessonController::class, 'show'])->whereNumber('id');

        // Shopping cart
        Route::get('/cart', [CartController::class, 'show']);
        Route::post('/cart/items', [CartController::class, 'storeItem']);
        Route::put('/cart/items/{id}', [CartController::class, 'updateItem'])->whereNumber('id');
        Route::delete('/cart/items/{id}', [CartController::class, 'destroyItem'])->whereNumber('id');

        // Shipping (RajaOngkir + sandbox simulation fallback)
        Route::post('/shipping/check-ongkir', [ShippingController::class, 'checkOngkir']);

        // Orders & Midtrans Snap payment
        Route::get('/orders', [OrderController::class, 'index']);
        Route::post('/orders', [OrderController::class, 'store'])->middleware('throttle:api-orders');
        Route::get('/orders/{id}', [OrderController::class, 'show'])->whereNumber('id');
        Route::post('/payments/midtrans/create', [MidtransPaymentController::class, 'create']);

        // My courses & learning progress
        Route::get('/my-courses', [MyCourseController::class, 'index']);
        Route::get('/my-courses/{id}', [MyCourseController::class, 'show'])->whereNumber('id');
        Route::get('/lessons/{id}/progress', [LearningProgressController::class, 'show'])->whereNumber('id');
        Route::post('/lessons/{id}/progress', [LearningProgressController::class, 'store'])->whereNumber('id');

        // Notifications
        Route::get('/notifications', [NotificationController::class, 'index']);
        Route::put('/notifications/{id}/read', [NotificationController::class, 'markAsRead'])->whereNumber('id');
    });
});
