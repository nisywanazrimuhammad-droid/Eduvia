@extends('adminlte::page')

@section('title', 'Pengiriman Modul')

@section('content_header')
    <div class="row align-items-center">
        <div class="col-sm-6">
            <h3 class="mb-0 fw-semibold">Manajemen Pengiriman Modul &amp; Sertifikat</h3>
        </div>
        <div class="col-sm-6">
            <ol class="breadcrumb float-sm-end mb-0">
                <li class="breadcrumb-item"><a href="{{ route('admin.dashboard') }}">Dashboard</a></li>
                <li class="breadcrumb-item active" aria-current="page">Pengiriman</li>
            </ol>
        </div>
    </div>
@endsection

@section('content')
    @include('admin.partials.flash')

    <div class="card border-0 shadow-sm">
        <div class="card-header">
            <h5 class="card-title mb-0 fw-semibold">Daftar Pengiriman ({{ $shipments->total() }})</h5>
        </div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Pesanan / Penerima</th>
                            <th>Alamat &amp; Koordinat</th>
                            <th>Kurir &amp; Ongkir</th>
                            <th>No. Resi &amp; Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse ($shipments as $shipment)
                            <tr>
                                <td class="small">
                                    <div class="fw-semibold">{{ $shipment->order?->order_code ?? '-' }}</div>
                                    <div>{{ $shipment->recipient_name }}</div>
                                    <div class="text-muted">{{ $shipment->order?->user?->email }}</div>
                                </td>
                                <td class="small" style="max-width: 280px;">
                                    <div>{{ $shipment->address }}</div>
                                    <div class="fw-semibold">{{ $shipment->city_name }}</div>
                                    @if ($shipment->latitude !== null && $shipment->longitude !== null)
                                        <a href="https://www.google.com/maps?q={{ $shipment->latitude }},{{ $shipment->longitude }}" target="_blank" rel="noopener noreferrer" class="badge text-bg-info text-decoration-none mt-1">
                                            <i class="bi bi-geo-alt-fill me-1"></i>Lihat di Google Maps ({{ $shipment->latitude }}, {{ $shipment->longitude }})
                                        </a>
                                    @endif
                                </td>
                                <td class="small">
                                    <div class="fw-semibold">{{ strtoupper((string) $shipment->courier) }} &mdash; {{ $shipment->service }}</div>
                                    <div class="text-muted">Rp {{ number_format((float) $shipment->shipping_cost, 0, ',', '.') }}</div>
                                </td>
                                <td style="min-width: 260px;">
                                    <form method="POST" action="{{ route('admin.shipments.update', $shipment) }}" class="d-flex flex-column gap-2">
                                        @csrf
                                        @method('PUT')
                                        <input type="text" name="tracking_number" value="{{ $shipment->tracking_number }}" class="form-control form-control-sm" placeholder="Input Nomor Resi...">
                                        <div class="d-flex gap-2">
                                            <select name="status" class="form-select form-select-sm">
                                                @foreach (['MENUNGGU', 'DIPROSES', 'DIKIRIM', 'SELESAI'] as $st)
                                                    <option value="{{ $st }}" @selected($shipment->status === $st)>{{ $st }}</option>
                                                @endforeach
                                            </select>
                                            <button type="submit" class="btn btn-sm btn-primary">Simpan</button>
                                        </div>
                                    </form>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="4" class="text-center text-muted py-4">Belum ada data pengiriman modul/sertifikat.</td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
        @if ($shipments->hasPages())
            <div class="card-footer">
                {{ $shipments->links() }}
            </div>
        @endif
    </div>
@endsection
