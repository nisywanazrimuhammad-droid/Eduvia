@extends('adminlte::page')

@section('title', 'Manajemen Pengguna')

@section('content_header')
    <div class="row align-items-center">
        <div class="col-sm-6">
            <h3 class="mb-0 fw-semibold">Manajemen Pengguna</h3>
        </div>
        <div class="col-sm-6">
            <ol class="breadcrumb float-sm-end mb-0">
                <li class="breadcrumb-item"><a href="{{ route('admin.dashboard') }}">Dashboard</a></li>
                <li class="breadcrumb-item active" aria-current="page">Pengguna</li>
            </ol>
        </div>
    </div>
@endsection

@section('content')
    @include('admin.partials.flash')

    <div class="card border-0 shadow-sm mb-3">
        <div class="card-body">
            <form method="GET" action="{{ route('admin.users.index') }}" class="row g-2 align-items-end">
                <div class="col-md-5">
                    <label for="search" class="form-label small fw-semibold">Cari Pengguna</label>
                    <input
                        type="text"
                        id="search"
                        name="search"
                        class="form-control"
                        value="{{ $search }}"
                        placeholder="Nama, email, universitas, atau NIP..."
                    >
                </div>
                <div class="col-md-3">
                    <label for="role" class="form-label small fw-semibold">Role</label>
                    <select name="role" id="role" class="form-select">
                        <option value="all" {{ $roleFilter === 'all' ? 'selected' : '' }}>Semua Role</option>
                        @foreach ($roles as $role)
                            <option value="{{ $role->name }}" {{ $roleFilter === $role->name ? 'selected' : '' }}>
                                {{ $role->display_name ?? ucfirst($role->name) }}
                            </option>
                        @endforeach
                    </select>
                </div>
                <div class="col-md-2">
                    <label for="verified" class="form-label small fw-semibold">Status Verifikasi</label>
                    <select name="verified" id="verified" class="form-select">
                        <option value="all" {{ $verifiedFilter === 'all' ? 'selected' : '' }}>Semua</option>
                        <option value="1" {{ $verifiedFilter === '1' ? 'selected' : '' }}>Terverifikasi / Aktif</option>
                        <option value="0" {{ $verifiedFilter === '0' ? 'selected' : '' }}>Belum Terverifikasi</option>
                    </select>
                </div>
                <div class="col-md-2 d-flex gap-2">
                    <button type="submit" class="btn btn-primary w-100">
                        <i class="bi bi-search me-1"></i> Filter
                    </button>
                    <a href="{{ route('admin.users.index') }}" class="btn btn-outline-secondary" title="Reset">
                        <i class="bi bi-arrow-clockwise"></i>
                    </a>
                </div>
            </form>
        </div>
    </div>

    <div class="card border-0 shadow-sm">
        <div class="card-header d-flex justify-content-between align-items-center">
            <h5 class="card-title mb-0 fw-semibold">Daftar Pengguna ({{ $users->total() }})</h5>
        </div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Nama &amp; Email</th>
                            <th>Role</th>
                            <th>Status</th>
                            <th>Aktivitas</th>
                            <th>Saldo Dompet</th>
                            <th class="text-end">Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse ($users as $user)
                            <tr>
                                <td>
                                    <div class="fw-semibold">{{ $user->name }}</div>
                                    <div class="text-muted small">{{ $user->email }}</div>
                                    @if ($user->university)
                                        <div class="text-muted small">{{ $user->university }}</div>
                                    @endif
                                </td>
                                <td>
                                    @php
                                        $roleBadge = match ($user->role?->name) {
                                            'admin' => 'text-bg-danger',
                                            'instructor' => 'text-bg-primary',
                                            default => 'text-bg-secondary',
                                        };
                                    @endphp
                                    <span class="badge {{ $roleBadge }}">
                                        {{ $user->role?->display_name ?? ucfirst((string) $user->role?->name) }}
                                    </span>
                                </td>
                                <td>
                                    @if ($user->is_verified)
                                        <span class="badge text-bg-success">
                                            <i class="bi bi-patch-check me-1"></i> Aktif / Terverifikasi
                                        </span>
                                    @else
                                        <span class="badge text-bg-warning">Nonaktif / Belum Verifikasi</span>
                                    @endif
                                </td>
                                <td class="small">
                                    <div>{{ $user->courses_count }} kursus</div>
                                    <div class="text-muted">{{ $user->enrollments_count }} enrollment</div>
                                </td>
                                <td class="small fw-semibold">
                                    Rp {{ number_format((float) ($user->wallet?->balance ?? 0), 0, ',', '.') }}
                                </td>
                                <td class="text-end">
                                    <a href="{{ route('admin.users.show', $user) }}" class="btn btn-sm btn-outline-primary">
                                        <i class="bi bi-eye me-1"></i> Detail &amp; Kelola
                                    </a>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="6" class="text-center text-muted py-4">
                                    Tidak ada pengguna yang cocok dengan filter pencarian.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
        @if ($users->hasPages())
            <div class="card-footer">
                {{ $users->links() }}
            </div>
        @endif
    </div>
@endsection
