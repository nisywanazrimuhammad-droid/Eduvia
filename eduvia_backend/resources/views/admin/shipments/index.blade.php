@extends('admin.layouts.app')

@section('title', 'Pengiriman')
@section('page_title', 'Manajemen Pengiriman Modul & Sertifikat')

@section('content')
<div class="card p-4">
    <div class="table-responsive">
        <table class="table table-hover align-middle">
            <thead class="table-light">
                <tr>
                    <th>Pesanan / Penerima</th>
                    <th>Alamat &amp; Koordinat</th>
                    <th>Kurir &amp; Ongkir</th>
                    <th>No. Resi &amp; Status</th>
                </tr>
            </thead>
            <tbody>
                @forelse($shipments as $shipment)
                <tr>
                    <td>
                        <div class="fw-semibold">{{ $shipment->order?->order_code ?? '-' }}</div>
                        <div>{{ $shipment->recipient_name }}</div>
                        <small class="text-muted">{{ $shipment->order?->user?->email }}</small>
                    </td>
                    <td style="max-width: 280px;">
                        <div class="small">{{ $shipment->address }}</div>
                        <div class="small fw-semibold">{{ $shipment->city_name }}</div>
                        @if($shipment->latitude !== null && $shipment->longitude !== null)
                            <a href="https://www.google.com/maps?q={{ $shipment->latitude }},{{ $shipment->longitude }}" target="_blank" rel="noopener" class="badge bg-tosca-soft text-tosca text-decoration-none mt-1">
                                <i class="bi bi-geo-alt-fill me-1"></i>Lihat di Google Maps ({{ $shipment->latitude }}, {{ $shipment->longitude }})
                            </a>
                        @endif
                    </td>
                    <td>
                        <div class="fw-semibold">{{ strtoupper($shipment->courier) }} — {{ $shipment->service }}</div>
                        <div class="small text-muted">Rp {{ number_format((float) $shipment->shipping_cost, 0, ',', '.') }}</div>
                    </td>
                    <td style="min-width: 260px;">
                        <form method="POST" action="{{ route('admin.shipments.update', $shipment->id) }}" class="d-flex flex-column gap-2">
                            @csrf @method('PUT')
                            <input type="text" name="tracking_number" value="{{ $shipment->tracking_number }}" class="form-control form-control-sm" placeholder="Input Nomor Resi...">
                            <div class="d-flex gap-2">
                                <select name="status" class="form-select form-select-sm">
                                    @foreach(['MENUNGGU', 'DIPROSES', 'DIKIRIM', 'SELESAI'] as $st)
                                        <option value="{{ $st }}" @selected($shipment->status === $st)>{{ $st }}</option>
                                    @endforeach
                                </select>
                                <button class="btn btn-sm btn-tosca">Simpan</button>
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
    {{ $shipments->links('pagination::bootstrap-5') }}
</div>
@endsection
