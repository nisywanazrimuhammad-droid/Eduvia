<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\PaymentLog;
use Illuminate\View\View;

class PaymentLogController extends Controller
{
    public function index(): View
    {
        $logs = PaymentLog::with(['order', 'payment'])
            ->latest()
            ->paginate(25);

        return view('admin.payment_logs.index', compact('logs'));
    }
}
