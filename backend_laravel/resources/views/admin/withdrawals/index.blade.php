@extends('adminlte::page')

@section('title', 'Penarikan Dana')

@section('content_header')
    <div class="row align-items-center">
        <div class="col-sm-6">
            <h3 class="mb-0 fw-semibold">Persetujuan Penarikan Dana</h3>
        </div>
        <div class="col-sm-6">
            <ol class="breadcrumb float-sm-end mb-0">
                <li class="breadcrumb-item"><a href="{{ route('admin.dashboard') }}">Dashboard</a></li>
                <li class="breadcrumb-item active" aria-current="page">Penarikan Dana</li>
            </ol>
        </div>
    </div>
@endsection

@section('content')
    @include('admin.partials.flash')

    <div class="row g-3 mb-3">
        <div class="col-md-4">
            <div class="card border-0 shadow-sm">
                <div class="card-body py-2 px-3">
                    <div class="small text-muted">Menunggu Persetujuan (Pending)</div>
                    <h5 class="fw-bold text-warning-emphasis mb-0">
                        {{ $summary['pending_count'] }} pengajuan (Rp {{ number_format($summary['pending_amount'], 0, ',', '.') }})
                    </h5>
                </div>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card border-0 shadow-sm">
                <div class="card-body py-2 px-3">
                    <div class="small text-muted">Disetujui</div>
                    <h5 class="fw-bold text-success mb-0">
                        {{ $summary['approved_count'] }} transaksi (Rp {{ number_format($summary['approved_amount'], 0, ',', '.') }})
                    </h5>
                </div>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card border-0 shadow-sm">
                <div class="card-body py-2 px-3">
                    <div class="small text-muted">Ditolak (Saldo Dikembalikan)</div>
                    <h5 class="fw-bold text-danger mb-0">{{ $summary['rejected_count'] }} transaksi</h5>
                </div>
            </div>
        </div>
    </div>

    <div class="card border-0 shadow-sm mb-3">
        <div class="card-body">
            <form method="GET" action="{{ route('admin.withdrawals.index') }}" class="row g-2 align-items-end">
                <div class="col-md-6">
                    <label for="search" class="form-label small fw-semibold">Cari Kode / Pengajar</label>
                    <input
                        type="text"
                        id="search"
                        name="search"
                        class="form-control"
                        value="{{ $search }}"
                        placeholder="Kode order, nama pengajar, atau email..."
                    >
                </div>
                <div class="col-md-4">
                    <label for="status" class="form-label small fw-semibold">Status Penarikan</label>
                    <select name="status" id="status" class="form-select">
                        <option value="all" {{ $statusFilter === 'all' ? 'selected' : '' }}>Semua Status</option>
                        <option value="pending" {{ $statusFilter === 'pending' ? 'selected' : '' }}>Menunggu (Pending)</option>
                        <option value="success" {{ $statusFilter === 'success' ? 'selected' : '' }}>Disetujui (Success)</option>
                        <option value="rejected" {{ $statusFilter === 'rejected' ? 'selected' : '' }}>Ditolak (Rejected)</option>
                    </select>
                </div>
                <div class="col-md-2 d-flex gap-2">
                    <button type="submit" class="btn btn-primary w-100">Filter</button>
                    <a href="{{ route('admin.withdrawals.index') }}" class="btn btn-outline-secondary" title="Reset">
                        <i class="bi bi-arrow-clockwise"></i>
                    </a>
                </div>
            </form>
        </div>
    </div>

    <div class="card border-0 shadow-sm">
        <div class="card-header">
            <h5 class="card-title mb-0 fw-semibold">Daftar Pengajuan Penarikan ({{ $withdrawals->total() }})</h5>
        </div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Kode &amp; Waktu</th>
                            <th>Pengajar</th>
                            <th>Rekening Tujuan</th>
                            <th class="text-end">Nominal</th>
                            <th>Status</th>
                            <th class="text-end">Keputusan Admin</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse ($withdrawals as $wd)
                            <tr>
                                <td>
                                    <div class="fw-semibold small">{{ $wd->order_code }}</div>
                                    <div class="text-muted small">{{ $wd->created_at?->format('d M Y H:i') }}</div>
                                </td>
                                <td class="small">
                                    <div class="fw-semibold">{{ $wd->user?->name ?? '-' }}</div>
                                    <div class="text-muted">
                                        Saldo saat ini: Rp {{ number_format((float) ($wd->user?->wallet?->balance ?? 0), 0, ',', '.') }}
                                    </div>
                                </td>
                                <td class="small">
                                    @if ($wd->bankAccount)
                                        <div class="fw-semibold">{{ $wd->bankAccount->bank_name }}</div>
                                        <div>{{ $wd->bankAccount->account_number }} ({{ $wd->bankAccount->account_holder }})</div>
                                    @else
                                        <span class="text-muted">{{ $wd->description ?? '-' }}</span>
                                    @endif
                                </td>
                                <td class="text-end fw-bold">
                                    Rp {{ number_format($wd->amount, 0, ',', '.') }}
                                </td>
                                <td>
                                    <span class="badge text-bg-{{ $wd->status === 'success' ? 'success' : ($wd->status === 'pending' ? 'warning' : 'danger') }}">
                                        {{ $wd->status === 'success' ? 'Disetujui' : ($wd->status === 'pending' ? 'Pending' : 'Ditolak') }}
                                    </span>
                                </td>
                                <td class="text-end">
                                    @if ($wd->status === 'pending')
                                        <div class="d-inline-flex gap-1">
                                            <form
                                                action="{{ route('admin.withdrawals.approve', $wd) }}"
                                                method="POST"
                                                onsubmit="return confirm('Setujui penarikan {{ $wd->order_code }} sebesar Rp {{ number_format($wd->amount, 0, ',', '.') }}?')"
                                            >
                                                @csrf
                                                <button type="submit" class="btn btn-sm btn-success">
                                                    <i class="bi bi-check-lg me-1"></i> Setujui
                                                </button>
                                            </form>

                                            <button
                                                type="button"
                                                class="btn btn-sm btn-danger"
                                                data-bs-toggle="modal"
                                                data-bs-target="#rejectModal{{ $wd->id }}"
                                            >
                                                <i class="bi bi-x-lg me-1"></i> Tolak
                                            </button>
                                        </div>

                                        {{-- Reject Modal --}}
                                        <div class="modal fade text-start" id="rejectModal{{ $wd->id }}" tabindex="-1" aria-hidden="true">
                                            <div class="modal-dialog">
                                                <form action="{{ route('admin.withdrawals.reject', $wd) }}" method="POST" class="modal-content">
                                                    @csrf
                                                    <div class="modal-header">
                                                        <h5 class="modal-title">Tolak Penarikan {{ $wd->order_code }}</h5>
                                                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                                    </div>
                                                    <div class="modal-body">
                                                        <p class="small text-muted">
                                                            Nominal <strong>Rp {{ number_format($wd->amount, 0, ',', '.') }}</strong> akan dikembalikan secara otomatis ke saldo dompet <strong>{{ $wd->user?->name }}</strong>.
                                                        </p>
                                                        <div class="mb-0">
                                                            <label for="reason{{ $wd->id }}" class="form-label small fw-semibold">Alasan Penolakan (Opsional)</label>
                                                            <input
                                                                type="text"
                                                                name="reason"
                                                                id="reason{{ $wd->id }}"
                                                                class="form-control"
                                                                maxlength="180"
                                                                placeholder="Contoh: Nomor rekening tujuan tidak valid"
                                                            >
                                                        </div>
                                                    </div>
                                                    <div class="modal-footer">
                                                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Batal</button>
                                                        <button type="submit" class="btn btn-danger">Tolak &amp; Kembalikan Saldo</button>
                                                    </div>
                                                </form>
                                            </div>
                                        </div>
                                    @else
                                        <span class="small text-muted">{{ $wd->updated_at?->format('d M Y H:i') }}</span>
                                    @endif
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="6" class="text-center text-muted py-4">
                                    Tidak ada permintaan penarikan dana.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
        @if ($withdrawals->hasPages())
            <div class="card-footer">
                {{ $withdrawals->links() }}
            </div>
        @endif
    </div>
@endsection
