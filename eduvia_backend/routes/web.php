<?php

use App\Http\Controllers\Admin\AdminAuthController;
use App\Http\Controllers\Admin\CourseController;
use App\Http\Controllers\Admin\DashboardController;
use App\Http\Controllers\Admin\NotificationController;
use App\Http\Controllers\Admin\OrderController;
use App\Http\Controllers\Admin\PaymentLogController;
use App\Http\Controllers\Admin\ShipmentController;
use App\Http\Controllers\Admin\UserController;
use App\Http\Controllers\Admin\WithdrawalController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return redirect()->route('admin.login');
});

Route::prefix('admin')->name('admin.')->group(function () {
    Route::get('/login', [AdminAuthController::class, 'showLoginForm'])->name('login');
    Route::post('/login', [AdminAuthController::class, 'login'])->name('login.submit');

    Route::middleware(['auth', 'admin.web'])->group(function () {
        Route::post('/logout', [AdminAuthController::class, 'logout'])->name('logout');

        Route::get('/', [DashboardController::class, 'index'])->name('dashboard');

        Route::get('/users', [UserController::class, 'index'])->name('users.index');
        Route::patch('/users/{id}/toggle-active', [UserController::class, 'toggleActive'])
            ->whereNumber('id')->name('users.toggle-active');

        Route::get('/courses', [CourseController::class, 'index'])->name('courses.index');
        Route::post('/courses', [CourseController::class, 'store'])->name('courses.store');
        Route::put('/courses/{id}', [CourseController::class, 'update'])
            ->whereNumber('id')->name('courses.update');
        Route::delete('/courses/{id}', [CourseController::class, 'destroy'])
            ->whereNumber('id')->name('courses.destroy');

        Route::get('/courses/{id}/lessons', [CourseController::class, 'lessonsIndex'])
            ->whereNumber('id')->name('courses.lessons');
        Route::post('/courses/{id}/lessons', [CourseController::class, 'lessonsStore'])
            ->whereNumber('id')->name('courses.lessons.store');
        Route::put('/lessons/{id}', [CourseController::class, 'lessonsUpdate'])
            ->whereNumber('id')->name('lessons.update');
        Route::delete('/lessons/{id}', [CourseController::class, 'lessonsDestroy'])
            ->whereNumber('id')->name('lessons.destroy');

        Route::get('/orders', [OrderController::class, 'index'])->name('orders.index');
        Route::post('/orders/{id}/verify', [OrderController::class, 'verify'])
            ->whereNumber('id')->name('orders.verify');

        Route::get('/shipments', [ShipmentController::class, 'index'])->name('shipments.index');
        Route::put('/shipments/{id}', [ShipmentController::class, 'update'])
            ->whereNumber('id')->name('shipments.update');

        Route::get('/notifications', [NotificationController::class, 'index'])->name('notifications.index');
        Route::post('/notifications', [NotificationController::class, 'store'])->name('notifications.store');

        Route::get('/withdrawals', [WithdrawalController::class, 'index'])->name('withdrawals.index');
        Route::post('/withdrawals/{id}/approve', [WithdrawalController::class, 'approve'])
            ->whereNumber('id')->name('withdrawals.approve');
        Route::post('/withdrawals/{id}/reject', [WithdrawalController::class, 'reject'])
            ->whereNumber('id')->name('withdrawals.reject');

        Route::get('/payment-logs', [PaymentLogController::class, 'index'])->name('payment-logs.index');
    });
});
