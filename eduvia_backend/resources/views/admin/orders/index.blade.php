@extends('admin.layouts.app')

@section('title', 'Pesanan & Pembayaran')
@section('page_title', 'Manajemen Pesanan & Pembayaran')

@section('content')
<div class="card p-4">
    <div class="table-responsive">
        <table class="table table-hover align-middle">
            <thead class="table-light">
                <tr>
                    <th>Kode Pesanan</th>
                    <th>Pelajar</th>
                    <th>Item Kursus</th>
                    <th>Total</th>
                    <th>Pembayaran</th>
                    <th>Status</th>
                    <th>Aksi</th>
                </tr>
            </thead>
            <tbody>
                @forelse($orders as $order)
                @php $latestPayment = $order->payments->last(); @endphp
                <tr>
                    <td class="fw-semibold">{{ $order->order_code }}</td>
                    <td>{{ $order->user?->name ?? '-' }}<br><small class="text-muted">{{ $order->user?->email }}</small></td>
                    <td>
                        @foreach($order->items as $item)
                            <div class="small">• {{ $item->course_title }}</div>
                        @endforeach
                    </td>
                    <td>Rp {{ number_format((float) $order->total_amount, 0, ',', '.') }}</td>
                    <td>
                        @if($latestPayment)
                            <div class="small fw-semibold text-uppercase">{{ $latestPayment->payment_method }}</div>
                            <small class="text-muted">{{ $latestPayment->payment_reference }}</small>
                        @else
                            <span class="text-muted small">-</span>
                        @endif
                    </td>
                    <td>
                        <span class="badge {{ strtoupper($order->status) === 'PAID' ? 'bg-success' : 'bg-warning text-dark' }}">
                            {{ strtoupper($order->status) }}
                        </span>
                    </td>
                    <td>
                        @if(strtoupper($order->status) !== 'PAID')
                        <form method="POST" action="{{ route('admin.orders.verify', $order->id) }}">
                            @csrf
                            <button class="btn btn-sm btn-success" onclick="return confirm('Verifikasi manual pesanan ini menjadi PAID?')">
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
    {{ $orders->links('pagination::bootstrap-5') }}
</div>
@endsection
