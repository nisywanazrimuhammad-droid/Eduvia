<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\CartController;
use App\Http\Controllers\Api\V1\CategoryController;
use App\Http\Controllers\Api\V1\CourseController;
use App\Http\Controllers\Api\V1\InstructorController;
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

        // Instructor / Dosen API (single backend for Pelajar & Pengajar)
        Route::prefix('instructor')->middleware('role:instructor,dosen,admin')->group(function () {
            Route::get('/dashboard', [InstructorController::class, 'dashboard']);

            // Courses CRUD
            Route::get('/courses', [InstructorController::class, 'courses']);
            Route::post('/courses', [InstructorController::class, 'storeCourse']);
            Route::put('/courses/{id}', [InstructorController::class, 'updateCourse'])->whereNumber('id');
            Route::delete('/courses/{id}', [InstructorController::class, 'destroyCourse'])->whereNumber('id');

            // Lessons / Materi CRUD
            Route::get('/courses/{id}/lessons', [InstructorController::class, 'lessons'])->whereNumber('id');
            Route::post('/courses/{id}/lessons', [InstructorController::class, 'storeLesson'])->whereNumber('id');
            Route::put('/lessons/{id}', [InstructorController::class, 'updateLesson'])->whereNumber('id');
            Route::delete('/lessons/{id}', [InstructorController::class, 'destroyLesson'])->whereNumber('id');

            // Live Class Schedules (Jitsi Meet)
            Route::get('/schedules', [InstructorController::class, 'schedules']);
            Route::post('/schedules', [InstructorController::class, 'storeSchedule']);
            Route::put('/schedules/{id}', [InstructorController::class, 'updateSchedule'])->whereNumber('id');
            Route::delete('/schedules/{id}', [InstructorController::class, 'destroySchedule'])->whereNumber('id');

            // Wallet, Bank Accounts & Withdrawals
            Route::get('/wallet', [InstructorController::class, 'wallet']);
            Route::get('/bank-accounts', [InstructorController::class, 'bankAccounts']);
            Route::post('/bank-accounts', [InstructorController::class, 'storeBankAccount']);
            Route::delete('/bank-accounts/{id}', [InstructorController::class, 'destroyBankAccount'])->whereNumber('id');
            Route::get('/withdrawals', [InstructorController::class, 'withdrawals']);
            Route::post('/withdrawals', [InstructorController::class, 'requestWithdrawal']);
        });
    });
});
