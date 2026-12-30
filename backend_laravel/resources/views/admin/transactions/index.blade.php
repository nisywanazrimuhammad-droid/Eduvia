@extends('adminlte::page')

@section('title', 'Riwayat Transaksi')

@section('content_header')
    <div class="row align-items-center">
        <div class="col-sm-6">
            <h3 class="mb-0 fw-semibold">Manajemen Transaksi</h3>
        </div>
        <div class="col-sm-6">
            <ol class="breadcrumb float-sm-end mb-0">
                <li class="breadcrumb-item"><a href="{{ route('admin.dashboard') }}">Dashboard</a></li>
                <li class="breadcrumb-item active" aria-current="page">Transaksi</li>
            </ol>
        </div>
    </div>
@endsection

@section('content')
    @include('admin.partials.flash')

    <div class="row g-3 mb-3">
        <div class="col-md-3 col-6">
            <div class="card border-0 shadow-sm">
                <div class="card-body py-2 px-3">
                    <div class="small text-muted">Total Transaksi</div>
                    <h5 class="fw-bold mb-0">{{ number_format($summary['total_count']) }}</h5>
                </div>
            </div>
        </div>
        <div class="col-md-3 col-6">
            <div class="card border-0 shadow-sm">
                <div class="card-body py-2 px-3">
                    <div class="small text-muted">Total Pemasukan Sukses</div>
                    <h5 class="fw-bold text-success mb-0">Rp {{ number_format($summary['income_amount'], 0, ',', '.') }}</h5>
                </div>
            </div>
        </div>
        <div class="col-md-3 col-6">
            <div class="card border-0 shadow-sm">
                <div class="card-body py-2 px-3">
                    <div class="small text-muted">Total Penarikan Disetujui</div>
                    <h5 class="fw-bold text-primary mb-0">Rp {{ number_format($summary['withdrawal_success_amount'], 0, ',', '.') }}</h5>
                </div>
            </div>
        </div>
        <div class="col-md-3 col-6">
            <div class="card border-0 shadow-sm">
                <div class="card-body py-2 px-3 d-flex justify-content-between align-items-center">
                    <div>
                        <div class="small text-muted">Penarikan Pending</div>
                        <h5 class="fw-bold text-warning-emphasis mb-0">{{ number_format($summary['pending_withdrawals_count']) }}</h5>
                    </div>
                    <a href="{{ route('admin.withdrawals.index', ['status' => 'pending']) }}" class="btn btn-sm btn-warning">
                        Review
                    </a>
                </div>
            </div>
        </div>
    </div>

    <div class="card border-0 shadow-sm mb-3">
        <div class="card-body">
            <form method="GET" action="{{ route('admin.transactions.index') }}" class="row g-2 align-items-end">
                <div class="col-md-5">
                    <label for="search" class="form-label small fw-semibold">Cari Transaksi</label>
                    <input
                        type="text"
                        id="search"
                        name="search"
                        class="form-control"
                        value="{{ $search }}"
                        placeholder="Kode order, deskripsi, nama, atau email..."
                    >
                </div>
                <div class="col-md-3">
                    <label for="type" class="form-label small fw-semibold">Tipe Transaksi</label>
                    <select name="type" id="type" class="form-select">
                        <option value="all" {{ $typeFilter === 'all' ? 'selected' : '' }}>Semua Tipe</option>
                        <option value="course_purchase" {{ $typeFilter === 'course_purchase' ? 'selected' : '' }}>Pembelian Kursus</option>
                        <option value="instructor_income" {{ $typeFilter === 'instructor_income' ? 'selected' : '' }}>Pemasukan Pengajar</option>
                        <option value="withdrawal" {{ $typeFilter === 'withdrawal' ? 'selected' : '' }}>Penarikan Dana</option>
                    </select>
                </div>
                <div class="col-md-2">
                    <label for="status" class="form-label small fw-semibold">Status</label>
                    <select name="status" id="status" class="form-select">
                        <option value="all" {{ $statusFilter === 'all' ? 'selected' : '' }}>Semua</option>
                        <option value="pending" {{ $statusFilter === 'pending' ? 'selected' : '' }}>Pending</option>
                        <option value="success" {{ $statusFilter === 'success' ? 'selected' : '' }}>Success</option>
                        <option value="paid" {{ $statusFilter === 'paid' ? 'selected' : '' }}>Paid</option>
                        <option value="rejected" {{ $statusFilter === 'rejected' ? 'selected' : '' }}>Rejected</option>
                    </select>
                </div>
                <div class="col-md-2 d-flex gap-2">
                    <button type="submit" class="btn btn-primary w-100">Filter</button>
                    <a href="{{ route('admin.transactions.index') }}" class="btn btn-outline-secondary" title="Reset">
                        <i class="bi bi-arrow-clockwise"></i>
                    </a>
                </div>
            </form>
        </div>
    </div>

    <div class="card border-0 shadow-sm">
        <div class="card-header">
            <h5 class="card-title mb-0 fw-semibold">Daftar Transaksi ({{ $transactions->total() }})</h5>
        </div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Order Code &amp; Tanggal</th>
                            <th>Pengguna</th>
                            <th>Tipe</th>
                            <th>Keterangan</th>
                            <th class="text-end">Nominal</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse ($transactions as $tx)
                            <tr>
                                <td>
                                    <div class="fw-semibold small">{{ $tx->order_code }}</div>
                                    <div class="text-muted small">{{ $tx->created_at?->format('d M Y H:i') }}</div>
                                </td>
                                <td class="small">
                                    <div>{{ $tx->user?->name ?? '-' }}</div>
                                    <div class="text-muted">{{ $tx->user?->email ?? '' }}</div>
                                </td>
                                <td>
                                    @if ($tx->type === 'withdrawal')
                                        <span class="badge text-bg-warning">Penarikan</span>
                                    @elseif ($tx->type === 'instructor_income')
                                        <span class="badge text-bg-success">Pemasukan</span>
                                    @else
                                        <span class="badge text-bg-info">Pembelian</span>
                                    @endif
                                </td>
                                <td class="small">
                                    <div>{{ $tx->description ?? '-' }}</div>
                                    @if ($tx->bankAccount)
                                        <div class="text-muted">
                                            {{ $tx->bankAccount->bank_name }} - {{ $tx->bankAccount->account_number }}
                                        </div>
                                    @endif
                                </td>
                                <td class="text-end fw-semibold small">
                                    Rp {{ number_format($tx->amount, 0, ',', '.') }}
                                </td>
                                <td>
                                    <span class="badge text-bg-{{ in_array($tx->status, ['success', 'paid']) ? 'success' : ($tx->status === 'pending' ? 'warning' : 'danger') }}">
                                        {{ ucfirst($tx->status) }}
                                    </span>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="6" class="text-center text-muted py-4">
                                    Tidak ada transaksi yang sesuai filter.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
        @if ($transactions->hasPages())
            <div class="card-footer">
                {{ $transactions->links() }}
            </div>
        @endif
    </div>
@endsection
