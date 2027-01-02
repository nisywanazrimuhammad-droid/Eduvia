@extends('admin.layouts.app')

@section('title', 'Log Pembayaran')
@section('page_title', 'Audit Log Pembayaran Midtrans')

@section('content')
<div class="card p-4">
    <div class="table-responsive">
        <table class="table table-hover align-middle">
            <thead class="table-light">
                <tr>
                    <th>Waktu</th>
                    <th>Order</th>
                    <th>Event</th>
                    <th>Status Code</th>
                    <th>Payload</th>
                </tr>
            </thead>
            <tbody>
                @forelse($logs as $log)
                <tr>
                    <td class="small text-muted">{{ $log->created_at?->format('d M Y H:i:s') }}</td>
                    <td class="fw-semibold">{{ $log->order?->order_code ?? ('#'.$log->order_id) }}</td>
                    <td><span class="badge bg-tosca-soft text-tosca">{{ $log->event_type }}</span></td>
                    <td>{{ $log->status_code ?? '-' }}</td>
                    <td style="max-width: 360px;">
                        <code class="small text-break">{{ json_encode($log->payload_json) }}</code>
                    </td>
                </tr>
                @empty
                <tr>
                    <td colspan="5" class="text-center text-muted py-4">Belum ada log pembayaran tercatat.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>
    {{ $logs->links('pagination::bootstrap-5') }}
</div>
@endsection
