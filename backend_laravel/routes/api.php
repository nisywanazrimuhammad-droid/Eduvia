<?php

use App\Http\Controllers\Api\AssignmentController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BankAccountController;
use App\Http\Controllers\Api\CourseCategoryController;
use App\Http\Controllers\Api\CourseController;
use App\Http\Controllers\Api\CourseModuleController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\DiscussionController;
use App\Http\Controllers\Api\EnrollmentController;
use App\Http\Controllers\Api\MessageController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\PaymentController;
use App\Http\Controllers\Api\ScheduleController;
use App\Http\Controllers\Api\SubmissionController;
use App\Http\Controllers\Api\TransactionController;
use App\Http\Controllers\Api\UserController;
use App\Http\Controllers\Api\WalletController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;

Route::get('/health', function () {
    try {
        DB::connection()->getPdo();
        $databaseName = DB::connection()->getDatabaseName();

        return response()->json([
            'success' => true,
            'message' => 'Backend EduVia Laravel 13 dan database terhubung.',
            'data' => [
                'laravel_version' => app()->version(),
                'php_version' => PHP_VERSION,
                'db_connection' => config('database.default'),
                'database' => $databaseName,
            ],
        ]);
    } catch (\Throwable $e) {
        return response()->json([
            'success' => false,
            'message' => 'Koneksi database gagal.',
            'error' => config('app.debug') ? $e->getMessage() : null,
        ], 500);
    }
});

Route::post('/payments/midtrans/callback', [PaymentController::class, 'midtransCallback']);

Route::prefix('auth')->group(function () {
    Route::post('/firebase', [AuthController::class, 'firebaseLogin']);

    Route::middleware('auth:sanctum')->group(function () {
        Route::post('/logout', [AuthController::class, 'logout']);
        Route::get('/profile', [AuthController::class, 'profile']);
        Route::put('/profile', [AuthController::class, 'updateProfile']);
    });
});

Route::middleware('auth:sanctum')->prefix('notifications')->group(function () {
    Route::get('/', [NotificationController::class, 'index']);
    Route::post('/token', [NotificationController::class, 'registerToken']);
    Route::delete('/token', [NotificationController::class, 'deactivateToken']);
    Route::post('/test-push', [NotificationController::class, 'testPush']);
    Route::patch('/read-all', [NotificationController::class, 'markAllAsRead']);
    Route::patch('/{id}/read', [NotificationController::class, 'markAsRead'])->whereNumber('id');
});

Route::get('/user', function (Request $request) {
    return response()->json([
        'success' => true,
        'data' => $request->user()?->load('role', 'wallet'),
    ]);
})->middleware('auth:sanctum');

Route::middleware('auth:sanctum')->group(function () {
    // Dashboard Pengajar
    Route::get('/dashboard', [DashboardController::class, 'index'])
        ->middleware('role:instructor,admin');

    // Users
    Route::get('/users', [UserController::class, 'index']);
    Route::get('/users/{user}', [UserController::class, 'show'])->whereNumber('user');
    Route::put('/users/{user}', [UserController::class, 'update'])->whereNumber('user');

    // Course Categories
    Route::get('/categories', [CourseCategoryController::class, 'index']);
    Route::get('/categories/{category}', [CourseCategoryController::class, 'show'])->whereNumber('category');
    Route::middleware('role:admin')->group(function () {
        Route::post('/categories', [CourseCategoryController::class, 'store']);
        Route::put('/categories/{category}', [CourseCategoryController::class, 'update'])->whereNumber('category');
        Route::delete('/categories/{category}', [CourseCategoryController::class, 'destroy'])->whereNumber('category');
    });

    // Courses & Course Modules
    Route::get('/courses', [CourseController::class, 'index']);
    Route::get('/courses/{course}', [CourseController::class, 'show'])->whereNumber('course');
    Route::get('/courses/{course}/modules', [CourseModuleController::class, 'index'])->whereNumber('course');

    Route::middleware('role:instructor,admin')->group(function () {
        Route::post('/courses', [CourseController::class, 'store']);
        Route::put('/courses/{course}', [CourseController::class, 'update'])->whereNumber('course');
        Route::patch('/courses/{course}', [CourseController::class, 'update'])->whereNumber('course');
        Route::delete('/courses/{course}', [CourseController::class, 'destroy'])->whereNumber('course');

        Route::post('/courses/{course}/modules', [CourseModuleController::class, 'store'])->whereNumber('course');
        Route::put('/courses/{course}/modules/{module}', [CourseModuleController::class, 'update'])
            ->whereNumber(['course', 'module']);
        Route::delete('/courses/{course}/modules/{module}', [CourseModuleController::class, 'destroy'])
            ->whereNumber(['course', 'module']);
    });

    // Schedules
    Route::get('/schedules', [ScheduleController::class, 'index']);
    Route::get('/schedules/{schedule}', [ScheduleController::class, 'show'])->whereNumber('schedule');
    Route::middleware('role:instructor,admin')->group(function () {
        Route::post('/schedules', [ScheduleController::class, 'store']);
        Route::put('/schedules/{schedule}', [ScheduleController::class, 'update'])->whereNumber('schedule');
        Route::patch('/schedules/{schedule}', [ScheduleController::class, 'update'])->whereNumber('schedule');
        Route::delete('/schedules/{schedule}', [ScheduleController::class, 'destroy'])->whereNumber('schedule');
    });

    // Enrollments & Certificates
    Route::get('/enrollments', [EnrollmentController::class, 'index']);
    Route::post('/enrollments', [EnrollmentController::class, 'store']);
    Route::get('/enrollments/{enrollment}', [EnrollmentController::class, 'show'])->whereNumber('enrollment');
    Route::middleware('role:instructor,admin')->group(function () {
        Route::get('/courses/{course}/enrollments', [EnrollmentController::class, 'byCourse'])->whereNumber('course');
        Route::put('/enrollments/{enrollment}', [EnrollmentController::class, 'update'])->whereNumber('enrollment');
        Route::patch('/enrollments/{enrollment}', [EnrollmentController::class, 'update'])->whereNumber('enrollment');
        Route::post('/enrollments/{enrollment}/certificate', [EnrollmentController::class, 'issueCertificate'])
            ->whereNumber('enrollment');
    });

    // Assignments, Questions & Submissions
    Route::get('/courses/{course}/assignments', [AssignmentController::class, 'indexByCourse'])->whereNumber('course');
    Route::get('/assignments/{assignment}', [AssignmentController::class, 'show'])->whereNumber('assignment');
    Route::post('/assignments/{assignment}/submissions', [SubmissionController::class, 'submit'])
        ->whereNumber('assignment');

    Route::middleware('role:instructor,admin')->group(function () {
        Route::post('/courses/{course}/assignments', [AssignmentController::class, 'store'])->whereNumber('course');
        Route::put('/assignments/{assignment}', [AssignmentController::class, 'update'])->whereNumber('assignment');
        Route::delete('/assignments/{assignment}', [AssignmentController::class, 'destroy'])->whereNumber('assignment');

        Route::post('/assignments/{assignment}/questions', [AssignmentController::class, 'storeQuestion'])
            ->whereNumber('assignment');
        Route::put('/questions/{question}', [AssignmentController::class, 'updateQuestion'])->whereNumber('question');
        Route::delete('/questions/{question}', [AssignmentController::class, 'destroyQuestion'])->whereNumber('question');

        Route::get('/assignments/{assignment}/submissions', [SubmissionController::class, 'indexByAssignment'])
            ->whereNumber('assignment');
        Route::post('/submissions/{submission}/grade', [SubmissionController::class, 'grade'])->whereNumber('submission');
        Route::patch('/submissions/{submission}/grade', [SubmissionController::class, 'grade'])->whereNumber('submission');
    });

    // Discussions & Comments
    Route::get('/discussions', [DiscussionController::class, 'index']);
    Route::get('/courses/{course}/discussions', [DiscussionController::class, 'indexByCourse'])->whereNumber('course');
    Route::post('/courses/{course}/discussions', [DiscussionController::class, 'store'])->whereNumber('course');
    Route::get('/discussions/{discussion}', [DiscussionController::class, 'show'])->whereNumber('discussion');
    Route::post('/discussions/{discussion}/comments', [DiscussionController::class, 'storeComment'])
        ->whereNumber('discussion');
    Route::post('/discussions/{discussion}/like', [DiscussionController::class, 'like'])
        ->whereNumber('discussion');
    Route::patch('/discussions/{discussion}/solve', [DiscussionController::class, 'solve'])
        ->middleware('role:instructor,admin')
        ->whereNumber('discussion');
    Route::delete('/discussions/{discussion}', [DiscussionController::class, 'destroy'])
        ->whereNumber('discussion');

    // Messages / Chat
    Route::get('/messages/conversations', [MessageController::class, 'conversations']);
    Route::patch('/messages/read-all', [MessageController::class, 'markConversationRead']);
    Route::get('/messages', [MessageController::class, 'index']);
    Route::post('/messages', [MessageController::class, 'store']);
    Route::patch('/messages/{message}/read', [MessageController::class, 'markAsRead'])->whereNumber('message');

    // Wallet, Bank Accounts & Transactions
    Route::get('/wallet', [WalletController::class, 'show']);
    Route::post('/wallet/withdraw', [WalletController::class, 'withdraw'])
        ->middleware('role:instructor,admin');

    Route::get('/bank-accounts', [BankAccountController::class, 'index']);
    Route::post('/bank-accounts', [BankAccountController::class, 'store']);
    Route::put('/bank-accounts/{bankAccount}', [BankAccountController::class, 'update'])
        ->whereNumber('bankAccount');
    Route::patch('/bank-accounts/{bankAccount}', [BankAccountController::class, 'update'])
        ->whereNumber('bankAccount');
    Route::patch('/bank-accounts/{bankAccount}/primary', [BankAccountController::class, 'setPrimary'])
        ->whereNumber('bankAccount');
    Route::delete('/bank-accounts/{bankAccount}', [BankAccountController::class, 'destroy'])
        ->whereNumber('bankAccount');

    Route::get('/transactions', [TransactionController::class, 'index']);
    Route::get('/transactions/{transaction}', [TransactionController::class, 'show'])->whereNumber('transaction');

    // Payments (Midtrans Snap)
    Route::post('/payments/midtrans/create', [PaymentController::class, 'createMidtransSnap']);
    Route::get('/payments/{transaction}', [PaymentController::class, 'show'])->whereNumber('transaction');
});
