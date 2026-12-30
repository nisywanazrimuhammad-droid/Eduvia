@extends('adminlte::page')

@section('title', 'Dashboard Admin')

@section('content_header')
    <div class="row align-items-center">
        <div class="col-sm-6">
            <h3 class="mb-0 fw-semibold">Dashboard Admin EduVia</h3>
        </div>
        <div class="col-sm-6">
            <ol class="breadcrumb float-sm-end mb-0">
                <li class="breadcrumb-item active" aria-current="page">Dashboard</li>
            </ol>
        </div>
    </div>
@endsection

@section('content')
    @include('admin.partials.flash')

    {{-- Primary KPI Row --}}
    <div class="row g-3 mb-4">
        <div class="col-sm-6 col-xl-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-start">
                        <div>
                            <div class="text-muted small fw-semibold text-uppercase">Total Pengguna</div>
                            <h2 class="fw-bold mt-1 mb-1">{{ number_format($stats['total_users']) }}</h2>
                            <div class="small text-muted">
                                {{ number_format($stats['total_instructors']) }} Pengajar &bull; {{ number_format($stats['total_students']) }} Siswa
                            </div>
                        </div>
                        <span class="badge text-bg-primary p-3 rounded-3">
                            <i class="bi bi-people fs-4"></i>
                        </span>
                    </div>
                </div>
                <div class="card-footer bg-transparent border-top-0 pt-0">
                    <a href="{{ route('admin.users.index') }}" class="small text-decoration-none">
                        Kelola Pengguna <i class="bi bi-arrow-right"></i>
                    </a>
                </div>
            </div>
        </div>

        <div class="col-sm-6 col-xl-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-start">
                        <div>
                            <div class="text-muted small fw-semibold text-uppercase">Total Kursus</div>
                            <h2 class="fw-bold mt-1 mb-1">{{ number_format($stats['total_courses']) }}</h2>
                            <div class="small text-muted">
                                {{ number_format($stats['active_courses']) }} Aktif &bull; {{ number_format($stats['draft_courses']) }} Draft &bull; {{ number_format($stats['total_enrollments']) }} Enrollment
                            </div>
                        </div>
                        <span class="badge text-bg-success p-3 rounded-3">
                            <i class="bi bi-journal-bookmark fs-4"></i>
                        </span>
                    </div>
                </div>
                <div class="card-footer bg-transparent border-top-0 pt-0">
                    <a href="{{ route('admin.courses.index') }}" class="small text-decoration-none">
                        Kelola Kursus <i class="bi bi-arrow-right"></i>
                    </a>
                </div>
            </div>
        </div>

        <div class="col-sm-6 col-xl-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-start">
                        <div>
                            <div class="text-muted small fw-semibold text-uppercase">Total Pemasukan</div>
                            <h2 class="fw-bold mt-1 mb-1">Rp {{ number_format($stats['total_income_amount'], 0, ',', '.') }}</h2>
                            <div class="small text-muted">
                                {{ number_format($stats['total_transactions']) }} total transaksi tercatat
                            </div>
                        </div>
                        <span class="badge text-bg-info p-3 rounded-3">
                            <i class="bi bi-graph-up-arrow fs-4"></i>
                        </span>
                    </div>
                </div>
                <div class="card-footer bg-transparent border-top-0 pt-0">
                    <a href="{{ route('admin.transactions.index') }}" class="small text-decoration-none">
                        Lihat Transaksi <i class="bi bi-arrow-right"></i>
                    </a>
                </div>
            </div>
        </div>

        <div class="col-sm-6 col-xl-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-start">
                        <div>
                            <div class="text-muted small fw-semibold text-uppercase">Penarikan Pending</div>
                            <h2 class="fw-bold mt-1 mb-1">{{ number_format($stats['pending_withdrawals_count']) }}</h2>
                            <div class="small text-muted">
                                Nominal: Rp {{ number_format($stats['pending_withdrawals_amount'], 0, ',', '.') }}
                            </div>
                        </div>
                        <span class="badge text-bg-warning p-3 rounded-3">
                            <i class="bi bi-cash-coin fs-4"></i>
                        </span>
                    </div>
                </div>
                <div class="card-footer bg-transparent border-top-0 pt-0">
                    <a href="{{ route('admin.withdrawals.index', ['status' => 'pending']) }}" class="small text-decoration-none">
                        Proses Penarikan <i class="bi bi-arrow-right"></i>
                    </a>
                </div>
            </div>
        </div>
    </div>

    {{-- Secondary Platform Stats --}}
    <div class="row g-3 mb-4">
        <div class="col-md-3 col-6">
            <div class="card border-0 shadow-sm">
                <div class="card-body py-2 px-3 d-flex justify-content-between align-items-center">
                    <div>
                        <span class="small text-muted d-block">Kategori Kursus</span>
                        <strong>{{ number_format($stats['total_categories']) }}</strong>
                    </div>
                    <i class="bi bi-tags text-secondary fs-4"></i>
                </div>
            </div>
        </div>
        <div class="col-md-3 col-6">
            <div class="card border-0 shadow-sm">
                <div class="card-body py-2 px-3 d-flex justify-content-between align-items-center">
                    <div>
                        <span class="small text-muted d-block">Jadwal Mengajar</span>
                        <strong>{{ number_format($stats['total_schedules']) }}</strong>
                    </div>
                    <i class="bi bi-calendar-week text-secondary fs-4"></i>
                </div>
            </div>
        </div>
        <div class="col-md-3 col-6">
            <div class="card border-0 shadow-sm">
                <div class="card-body py-2 px-3 d-flex justify-content-between align-items-center">
                    <div>
                        <span class="small text-muted d-block">Total Saldo Dompet</span>
                        <strong>Rp {{ number_format($stats['total_wallet_balance'], 0, ',', '.') }}</strong>
                    </div>
                    <i class="bi bi-wallet2 text-secondary fs-4"></i>
                </div>
            </div>
        </div>
        <div class="col-md-3 col-6">
            <div class="card border-0 shadow-sm">
                <div class="card-body py-2 px-3 d-flex justify-content-between align-items-center">
                    <div>
                        <span class="small text-muted d-block">Notifikasi Terkirim</span>
                        <strong>{{ number_format($stats['total_notifications']) }}</strong>
                    </div>
                    <i class="bi bi-bell text-secondary fs-4"></i>
                </div>
            </div>
        </div>
    </div>

    <div class="row g-4">
        {{-- Recent Transactions --}}
        <div class="col-lg-7">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h5 class="card-title mb-0 fw-semibold">
                        <i class="bi bi-receipt me-1"></i> Transaksi Terbaru
                    </h5>
                    <a href="{{ route('admin.transactions.index') }}" class="btn btn-sm btn-outline-primary">
                        Semua Transaksi
                    </a>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Kode / Deskripsi</th>
                                    <th>Pengguna</th>
                                    <th>Tipe</th>
                                    <th class="text-end">Nominal</th>
                                    <th>Status</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse ($recentTransactions as $tx)
                                    <tr>
                                        <td>
                                            <div class="fw-semibold small">{{ $tx->order_code }}</div>
                                            <div class="text-muted small text-truncate" style="max-width: 210px;">
                                                {{ $tx->description ?? ($tx->course?->title ?? '-') }}
                                            </div>
                                        </td>
                                        <td class="small">{{ $tx->user?->name ?? '-' }}</td>
                                        <td>
                                            @if ($tx->type === 'withdrawal')
                                                <span class="badge text-bg-warning">Penarikan</span>
                                            @elseif ($tx->type === 'instructor_income')
                                                <span class="badge text-bg-success">Pemasukan</span>
                                            @else
                                                <span class="badge text-bg-info">Pembelian</span>
                                            @endif
                                        </td>
                                        <td class="text-end fw-semibold small">
                                            Rp {{ number_format($tx->amount, 0, ',', '.') }}
                                        </td>
                                        <td>
                                            @php
                                                $statusClass = match ($tx->status) {
                                                    'success', 'paid' => 'text-bg-success',
                                                    'pending' => 'text-bg-warning',
                                                    'rejected' => 'text-bg-danger',
                                                    default => 'text-bg-secondary',
                                                };
                                            @endphp
                                            <span class="badge {{ $statusClass }}">{{ ucfirst($tx->status) }}</span>
                                        </td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="5" class="text-center text-muted py-4">
                                            Belum ada aktivitas transaksi.
                                        </td>
                                    </tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        {{-- Pending Withdrawals & Recent Courses --}}
        <div class="col-lg-5">
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h5 class="card-title mb-0 fw-semibold">
                        <i class="bi bi-hourglass-split me-1"></i> Antrean Penarikan Dana
                    </h5>
                    <a href="{{ route('admin.withdrawals.index', ['status' => 'pending']) }}" class="btn btn-sm btn-outline-warning">
                        Kelola
                    </a>
                </div>
                <div class="card-body p-0">
                    <div class="list-group list-group-flush">
                        @forelse ($pendingWithdrawals as $wd)
                            <div class="list-group-item d-flex justify-content-between align-items-center">
                                <div>
                                    <div class="fw-semibold small">{{ $wd->user?->name ?? 'Pengajar' }}</div>
                                    <div class="text-muted small">
                                        {{ $wd->order_code }} &bull; {{ $wd->bankAccount?->bank_name ?? 'Rekening' }}
                                    </div>
                                </div>
                                <div class="text-end">
                                    <div class="fw-bold small text-warning-emphasis">
                                        Rp {{ number_format($wd->amount, 0, ',', '.') }}
                                    </div>
                                    <span class="badge text-bg-warning">Pending</span>
                                </div>
                            </div>
                        @empty
                            <div class="p-3 text-center text-muted small">
                                Tidak ada pengajuan penarikan pending.
                            </div>
                        @endforelse
                    </div>
                </div>
            </div>

            <div class="card border-0 shadow-sm">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h5 class="card-title mb-0 fw-semibold">
                        <i class="bi bi-journal-bookmark me-1"></i> Kursus Terbaru
                    </h5>
                    <a href="{{ route('admin.courses.index') }}" class="btn btn-sm btn-outline-secondary">
                        Semua
                    </a>
                </div>
                <div class="card-body p-0">
                    <div class="list-group list-group-flush">
                        @forelse ($recentCourses as $course)
                            <a href="{{ route('admin.courses.show', $course) }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
                                <div>
                                    <div class="fw-semibold small">{{ $course->title }}</div>
                                    <div class="text-muted small">
                                        {{ $course->instructor?->name ?? '-' }} &bull; {{ $course->enrollments_count }} siswa
                                    </div>
                                </div>
                                <span class="badge {{ $course->status === 'active' ? 'text-bg-success' : ($course->status === 'draft' ? 'text-bg-warning' : 'text-bg-secondary') }}">
                                    {{ $course->status === 'active' ? 'Aktif' : ucfirst($course->status) }}
                                </span>
                            </a>
                        @empty
                            <div class="p-3 text-center text-muted small">
                                Belum ada kursus terdaftar.
                            </div>
                        @endforelse
                    </div>
                </div>
            </div>
        </div>
    </div>
@endsection
