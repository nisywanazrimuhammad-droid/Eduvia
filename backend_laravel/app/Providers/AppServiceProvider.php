<?php

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Pagination\Paginator;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Mitigasi batas panjang index utf8mb4 pada MariaDB 10.4.32
        Schema::defaultStringLength(191);
        Paginator::useBootstrapFive();

        RateLimiter::for('api', function (Request $request) {
            return Limit::perMinute(60)->by(
                $request->user()?->id ? 'user:' . $request->user()->id : 'ip:' . $request->ip()
            );
        });

        RateLimiter::for('api-orders', function (Request $request) {
            return Limit::perMinute(15)->by(
                $request->user()?->id ? 'order-user:' . $request->user()->id : 'order-ip:' . $request->ip()
            );
        });
    }
}
