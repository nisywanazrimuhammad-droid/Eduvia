@extends('admin.layouts.app')

@section('title', 'Dashboard')
@section('page_title', 'Ringkasan Dashboard')

@section('content')
<div class="row g-3 mb-4">
    <div class="col-sm-6 col-xl-3">
        <div class="card p-3">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-muted small">Total Pelajar</div>
                    <h3 class="fw-bold mb-0">{{ $stats['total_students'] }}</h3>
                </div>
                <div class="rounded-3 bg-tosca-soft text-tosca p-3"><i class="bi bi-people fs-4"></i></div>
            </div>
        </div>
    </div>
    <div class="col-sm-6 col-xl-3">
        <div class="card p-3">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-muted small">Total Kursus</div>
                    <h3 class="fw-bold mb-0">{{ $stats['total_courses'] }}</h3>
                </div>
                <div class="rounded-3 bg-tosca-soft text-tosca p-3"><i class="bi bi-book fs-4"></i></div>
            </div>
        </div>
    </div>
    <div class="col-sm-6 col-xl-3">
        <div class="card p-3">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-muted small">Total Transaksi PAID</div>
                    <h3 class="fw-bold mb-0">{{ $stats['total_paid_transactions'] }}</h3>
                </div>
                <div class="rounded-3 bg-success bg-opacity-10 text-success p-3"><i class="bi bi-check2-circle fs-4"></i></div>
            </div>
        </div>
    </div>
    <div class="col-sm-6 col-xl-3">
        <div class="card p-3">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-muted small">Total Pengiriman</div>
                    <h3 class="fw-bold mb-0">{{ $stats['total_shipments'] }}</h3>
                </div>
                <div class="rounded-3 bg-warning bg-opacity-10 text-warning p-3"><i class="bi bi-truck fs-4"></i></div>
            </div>
        </div>
    </div>
</div>

<div class="card p-4">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h6 class="fw-bold mb-0">Pesanan Terbaru</h6>
        <a href="{{ route('admin.orders.index') }}" class="btn btn-sm btn-outline-secondary">Lihat Semua</a>
    </div>
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead class="table-light">
                <tr>
                    <th>Kode Pesanan</th>
                    <th>Pelajar</th>
                    <th>Total</th>
                    <th>Status</th>
                    <th>Pengiriman</th>
                    <th>Tanggal</th>
                </tr>
            </thead>
            <tbody>
                @forelse($recentOrders as $order)
                <tr>
                    <td class="fw-semibold">{{ $order->order_code }}</td>
                    <td>{{ $order->user?->name ?? '-' }}</td>
                    <td>Rp {{ number_format((float) $order->total_amount, 0, ',', '.') }}</td>
                    <td>
                        <span class="badge {{ strtoupper($order->status) === 'PAID' ? 'bg-success' : 'bg-warning text-dark' }}">
                            {{ strtoupper($order->status) }}
                        </span>
                    </td>
                    <td>
                        @if($order->shipment)
                            <span class="badge bg-info text-dark">{{ $order->shipment->courier }} ({{ $order->shipment->status }})</span>
                        @else
                            <span class="text-muted small">Digital</span>
                        @endif
                    </td>
                    <td class="small text-muted">{{ $order->created_at?->format('d M Y H:i') }}</td>
                </tr>
                @empty
                <tr>
                    <td colspan="6" class="text-center text-muted py-4">Belum ada pesanan.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
@endsection
