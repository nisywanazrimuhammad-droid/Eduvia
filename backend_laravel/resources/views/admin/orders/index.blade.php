@extends('adminlte::page')

@section('title', 'Pesanan & Pembayaran')

@section('content_header')
    <div class="row align-items-center">
        <div class="col-sm-6">
            <h3 class="mb-0 fw-semibold">Manajemen Pesanan &amp; Pembayaran</h3>
        </div>
        <div class="col-sm-6">
            <ol class="breadcrumb float-sm-end mb-0">
                <li class="breadcrumb-item"><a href="{{ route('admin.dashboard') }}">Dashboard</a></li>
                <li class="breadcrumb-item active" aria-current="page">Pesanan</li>
            </ol>
        </div>
    </div>
@endsection

@section('content')
    @include('admin.partials.flash')

    <div class="card border-0 shadow-sm mb-3">
        <div class="card-body">
            <form method="GET" action="{{ route('admin.orders.index') }}" class="row g-2 align-items-end">
                <div class="col-md-4">
                    <label for="status" class="form-label small fw-semibold">Filter Status</label>
                    <select name="status" id="status" class="form-select">
                        <option value="ALL" {{ $statusFilter === 'ALL' ? 'selected' : '' }}>Semua Status</option>
                        <option value="pending" {{ $statusFilter === 'PENDING' ? 'selected' : '' }}>Pending</option>
                        <option value="PAID" {{ $statusFilter === 'PAID' ? 'selected' : '' }}>PAID (Lunas)</option>
                        <option value="EXPIRED" {{ $statusFilter === 'EXPIRED' ? 'selected' : '' }}>Expired</option>
                    </select>
                </div>
                <div class="col-md-2">
                    <button type="submit" class="btn btn-primary w-100">
                        <i class="bi bi-funnel me-1"></i> Filter
                    </button>
                </div>
            </form>
        </div>
    </div>

    <div class="card border-0 shadow-sm">
        <div class="card-header">
            <h5 class="card-title mb-0 fw-semibold">Daftar Pesanan ({{ $orders->total() }})</h5>
        </div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Kode Pesanan</th>
                            <th>Pelajar</th>
                            <th>Item Kursus</th>
                            <th>Total</th>
                            <th>Pembayaran</th>
                            <th>Status</th>
                            <th class="text-end">Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse ($orders as $order)
                            @php($latestPayment = $order->payments->last())
                            <tr>
                                <td class="fw-semibold">{{ $order->order_code }}</td>
                                <td class="small">
                                    <div>{{ $order->user?->name ?? '-' }}</div>
                                    <div class="text-muted">{{ $order->user?->email }}</div>
                                </td>
                                <td class="small">
                                    @foreach ($order->items as $item)
                                        <div>&bull; {{ $item->course_title }}</div>
                                    @endforeach
                                </td>
                                <td class="small fw-semibold">Rp {{ number_format((float) $order->total_amount, 0, ',', '.') }}</td>
                                <td class="small">
                                    @if ($latestPayment)
                                        <div class="fw-semibold text-uppercase">{{ $latestPayment->payment_method }}</div>
                                        <div class="text-muted">{{ $latestPayment->payment_reference }}</div>
                                    @else
                                        <span class="text-muted">-</span>
                                    @endif
                                </td>
                                <td>
                                    <span class="badge {{ strtoupper((string) $order->status) === 'PAID' ? 'text-bg-success' : 'text-bg-warning' }}">
                                        {{ strtoupper((string) $order->status) }}
                                    </span>
                                </td>
                                <td class="text-end">
                                    @if (strtoupper((string) $order->status) !== 'PAID')
                                        <form method="POST" action="{{ route('admin.orders.verify', $order) }}">
                                            @csrf
                                            <button type="submit" class="btn btn-sm btn-success" onclick="return confirm('Verifikasi manual pesanan ini menjadi PAID?')">
                                                <i class="bi bi-check-lg me-1"></i> Verifikasi PAID
                                            </button>
                                        </form>
                                    @else
                                        <span class="text-success small fw-semibold"><i class="bi bi-check-all"></i> Terverifikasi</span>
                                    @endif
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="7" class="text-center text-muted py-4">Belum ada pesanan.</td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
        @if ($orders->hasPages())
            <div class="card-footer">
                {{ $orders->links() }}
            </div>
        @endif
    </div>
@endsection
