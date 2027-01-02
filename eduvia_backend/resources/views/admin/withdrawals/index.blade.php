@extends('admin.layouts.app')

@section('title', 'Saldo & Penarikan Dosen')
@section('page_title', 'Saldo Dompet & Penarikan Dosen')

@section('content')
<div class="card p-4 mb-4">
    <h6 class="fw-bold text-tosca mb-3">Ringkasan Saldo Pengajar</h6>
    <div class="table-responsive">
        <table class="table table-sm table-hover align-middle mb-0">
            <thead class="table-light">
                <tr>
                    <th>Pengajar / Dosen</th>
                    <th>Email</th>
                    <th>Saldo Tersedia</th>
                    <th>Pendapatan Bulan Ini</th>
                </tr>
            </thead>
            <tbody>
                @forelse($wallets as $wallet)
                <tr>
                    <td class="fw-semibold">{{ $wallet->user?->name ?? '-' }}</td>
                    <td class="text-muted small">{{ $wallet->user?->email ?? '-' }}</td>
                    <td class="fw-bold text-success">Rp {{ number_format((float) $wallet->balance, 0, ',', '.') }}</td>
                    <td>Rp {{ number_format((float) $wallet->monthly_income, 0, ',', '.') }}</td>
                </tr>
                @empty
                <tr>
                    <td colspan="4" class="text-center text-muted py-3">Belum ada saldo pengajar tercatat.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>

<div class="card p-4">
    <h6 class="fw-bold text-tosca mb-3">Daftar Permintaan Penarikan Saldo</h6>
    <div class="table-responsive">
        <table class="table table-hover align-middle">
            <thead class="table-light">
                <tr>
                    <th>Kode / Waktu</th>
                    <th>Pengajar</th>
                    <th>Rekening Tujuan</th>
                    <th>Nominal</th>
                    <th>Status</th>
                    <th>Aksi</th>
                </tr>
            </thead>
            <tbody>
                @forelse($withdrawals as $wd)
                <tr>
                    <td>
                        <div class="fw-semibold">{{ $wd->withdrawal_code }}</div>
                        <small class="text-muted">{{ $wd->created_at?->format('d M Y H:i') }}</small>
                    </td>
                    <td>{{ $wd->user?->name ?? '-' }}</td>
                    <td>
                        @if($wd->bankAccount)
                            <div class="small fw-semibold">{{ $wd->bankAccount->bank_name }}</div>
                            <div class="small text-muted">{{ $wd->bankAccount->account_number }} — {{ $wd->bankAccount->account_holder }}</div>
                        @else
                            <span class="text-muted small">-</span>
                        @endif
                    </td>
                    <td class="fw-semibold">Rp {{ number_format((float) $wd->amount, 0, ',', '.') }}</td>
                    <td>
                        @if($wd->status === 'approved')
                            <span class="badge bg-success">Disetujui</span>
                        @elseif($wd->status === 'rejected')
                            <span class="badge bg-danger">Ditolak</span>
                        @else
                            <span class="badge bg-warning text-dark">Pending</span>
                        @endif
                        @if($wd->admin_notes)
                            <div class="small text-muted mt-1">{{ $wd->admin_notes }}</div>
                        @endif
                    </td>
                    <td style="min-width: 210px;">
                        @if($wd->status === 'pending')
                            <div class="d-flex gap-2 flex-wrap">
                                <form method="POST" action="{{ route('admin.withdrawals.approve', $wd->id) }}">
                                    @csrf
                                    <button type="submit" class="btn btn-sm btn-success">Setujui</button>
                                </form>
                                <form method="POST" action="{{ route('admin.withdrawals.reject', $wd->id) }}" class="d-flex gap-1">
                                    @csrf
                                    <input type="text" name="admin_notes" class="form-control form-control-sm" placeholder="Alasan..." style="width: 110px;">
                                    <button type="submit" class="btn btn-sm btn-outline-danger">Tolak</button>
                                </form>
                            </div>
                        @else
                            <small class="text-muted">Oleh {{ $wd->processor?->name ?? 'Admin' }}</small>
                        @endif
                    </td>
                </tr>
                @empty
                <tr>
                    <td colspan="6" class="text-center text-muted py-4">Belum ada permintaan penarikan saldo.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>
    {{ $withdrawals->links('pagination::bootstrap-5') }}
</div>
@endsection
