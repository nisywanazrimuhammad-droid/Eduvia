@extends('adminlte::page')

@section('title', 'Detail Pengguna')

@section('content_header')
    <div class="row align-items-center">
        <div class="col-sm-6">
            <h3 class="mb-0 fw-semibold">Detail Pengguna</h3>
        </div>
        <div class="col-sm-6">
            <ol class="breadcrumb float-sm-end mb-0">
                <li class="breadcrumb-item"><a href="{{ route('admin.dashboard') }}">Dashboard</a></li>
                <li class="breadcrumb-item"><a href="{{ route('admin.users.index') }}">Pengguna</a></li>
                <li class="breadcrumb-item active" aria-current="page">{{ $user->name }}</li>
            </ol>
        </div>
    </div>
@endsection

@section('content')
    @include('admin.partials.flash')

    <div class="row g-4">
        {{-- Profile & Role Edit --}}
        <div class="col-lg-5">
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-header">
                    <h5 class="card-title mb-0 fw-semibold">Informasi Profil</h5>
                </div>
                <div class="card-body">
                    <div class="mb-3">
                        <h4 class="fw-bold mb-1">{{ $user->name }}</h4>
                        <div class="text-muted">{{ $user->email }}</div>
                    </div>
                    <dl class="row small mb-0">
                        <dt class="col-sm-5 text-muted">Role Saat Ini</dt>
                        <dd class="col-sm-7">{{ $user->role?->display_name ?? '-' }}</dd>

                        <dt class="col-sm-5 text-muted">Firebase UID</dt>
                        <dd class="col-sm-7 text-break">{{ $user->firebase_uid ?? '-' }}</dd>

                        <dt class="col-sm-5 text-muted">NIP / ID</dt>
                        <dd class="col-sm-7">{{ $user->nip ?? '-' }}</dd>

                        <dt class="col-sm-5 text-muted">Institusi</dt>
                        <dd class="col-sm-7">{{ $user->university ?? '-' }}</dd>

                        <dt class="col-sm-5 text-muted">Fakultas / Prodi</dt>
                        <dd class="col-sm-7">{{ trim(($user->faculty ?? '') . ' ' . ($user->department ?? '')) ?: '-' }}</dd>

                        <dt class="col-sm-5 text-muted">No. Telepon</dt>
                        <dd class="col-sm-7">{{ $user->phone ?? '-' }}</dd>

                        <dt class="col-sm-5 text-muted">Saldo Dompet</dt>
                        <dd class="col-sm-7 fw-semibold">
                            Rp {{ number_format((float) ($user->wallet?->balance ?? 0), 0, ',', '.') }}
                        </dd>

                        <dt class="col-sm-5 text-muted">Bergabung</dt>
                        <dd class="col-sm-7">{{ $user->created_at?->format('d M Y H:i') ?? '-' }}</dd>
                    </dl>
                </div>
            </div>

            <div class="card border-0 shadow-sm">
                <div class="card-header">
                    <h5 class="card-title mb-0 fw-semibold">Ubah Role &amp; Status</h5>
                </div>
                <div class="card-body">
                    <form action="{{ route('admin.users.update', $user) }}" method="POST">
                        @csrf
                        @method('PUT')

                        <div class="mb-3">
                            <label for="role_id" class="form-label fw-semibold small">Role Pengguna</label>
                            <select name="role_id" id="role_id" class="form-select" required>
                                @foreach ($roles as $role)
                                    <option value="{{ $role->id }}" {{ (int) $user->role_id === (int) $role->id ? 'selected' : '' }}>
                                        {{ $role->display_name ?? ucfirst($role->name) }} ({{ $role->name }})
                                    </option>
                                @endforeach
                            </select>
                        </div>

                        <div class="mb-3">
                            <label for="is_verified" class="form-label fw-semibold small">Status Akun / Verifikasi</label>
                            <select name="is_verified" id="is_verified" class="form-select" required>
                                <option value="1" {{ $user->is_verified ? 'selected' : '' }}>Aktif / Terverifikasi</option>
                                <option value="0" {{ ! $user->is_verified ? 'selected' : '' }}>Nonaktif / Belum Verifikasi</option>
                            </select>
                        </div>

                        <div class="d-flex justify-content-between">
                            <a href="{{ route('admin.users.index') }}" class="btn btn-outline-secondary">
                                <i class="bi bi-arrow-left me-1"></i> Kembali
                            </a>
                            <button type="submit" class="btn btn-primary">
                                <i class="bi bi-save me-1"></i> Simpan Perubahan
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        {{-- Courses & Transactions --}}
        <div class="col-lg-7">
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-header">
                    <h5 class="card-title mb-0 fw-semibold">
                        Kursus yang Diampu ({{ $user->courses_count }})
                    </h5>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-sm table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Judul Kursus</th>
                                    <th>Kategori</th>
                                    <th>Siswa</th>
                                    <th>Status</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse ($recentCourses as $course)
                                    <tr>
                                        <td>
                                            <a href="{{ route('admin.courses.show', $course) }}" class="fw-semibold text-decoration-none">
                                                {{ $course->title }}
                                            </a>
                                        </td>
                                        <td class="small">{{ $course->category?->name ?? '-' }}</td>
                                        <td class="small">{{ $course->enrollments_count }}</td>
                                        <td>
                                            <span class="badge {{ $course->status === 'active' ? 'text-bg-success' : ($course->status === 'draft' ? 'text-bg-warning' : 'text-bg-secondary') }}">
                                                {{ $course->status === 'active' ? 'Aktif' : ucfirst($course->status) }}
                                            </span>
                                        </td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="4" class="text-center text-muted py-3 small">
                                            Belum memiliki kursus.
                                        </td>
                                    </tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <div class="card border-0 shadow-sm">
                <div class="card-header">
                    <h5 class="card-title mb-0 fw-semibold">
                        Riwayat Transaksi Terbaru ({{ $user->transactions_count }})
                    </h5>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-sm table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Kode</th>
                                    <th>Tipe</th>
                                    <th class="text-end">Nominal</th>
                                    <th>Status</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse ($recentTransactions as $tx)
                                    <tr>
                                        <td class="small fw-semibold">{{ $tx->order_code }}</td>
                                        <td class="small">{{ $tx->type }}</td>
                                        <td class="small text-end">Rp {{ number_format($tx->amount, 0, ',', '.') }}</td>
                                        <td>
                                            <span class="badge text-bg-{{ in_array($tx->status, ['success', 'paid']) ? 'success' : ($tx->status === 'pending' ? 'warning' : 'danger') }}">
                                                {{ ucfirst($tx->status) }}
                                            </span>
                                        </td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="4" class="text-center text-muted py-3 small">
                                            Belum ada riwayat transaksi.
                                        </td>
                                    </tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
@endsection
