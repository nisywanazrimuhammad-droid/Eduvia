@extends('adminlte::page')

@section('title', 'Manajemen Kursus')

@section('content_header')
    <div class="row align-items-center">
        <div class="col-sm-6">
            <h3 class="mb-0 fw-semibold">Manajemen Kursus</h3>
        </div>
        <div class="col-sm-6">
            <ol class="breadcrumb float-sm-end mb-0">
                <li class="breadcrumb-item"><a href="{{ route('admin.dashboard') }}">Dashboard</a></li>
                <li class="breadcrumb-item active" aria-current="page">Kursus</li>
            </ol>
        </div>
    </div>
@endsection

@section('content')
    @include('admin.partials.flash')

    <div class="card border-0 shadow-sm mb-3">
        <div class="card-body">
            <form method="GET" action="{{ route('admin.courses.index') }}" class="row g-2 align-items-end">
                <div class="col-md-4">
                    <label for="search" class="form-label small fw-semibold">Cari Kursus / Pengajar</label>
                    <input
                        type="text"
                        id="search"
                        name="search"
                        class="form-control"
                        value="{{ $search }}"
                        placeholder="Judul, kode kelas, lokasi, atau pengajar..."
                    >
                </div>
                <div class="col-md-3">
                    <label for="category_id" class="form-label small fw-semibold">Kategori</label>
                    <select name="category_id" id="category_id" class="form-select">
                        <option value="">Semua Kategori</option>
                        @foreach ($categories as $category)
                            <option value="{{ $category->id }}" {{ (string) $category->id === $categoryId ? 'selected' : '' }}>
                                {{ $category->name }}
                            </option>
                        @endforeach
                    </select>
                </div>
                <div class="col-md-3">
                    <label for="status" class="form-label small fw-semibold">Status Publikasi</label>
                    <select name="status" id="status" class="form-select">
                        <option value="all" {{ $statusFilter === 'all' ? 'selected' : '' }}>Semua Status</option>
                        <option value="active" {{ $statusFilter === 'active' ? 'selected' : '' }}>Aktif / Published</option>
                        <option value="draft" {{ $statusFilter === 'draft' ? 'selected' : '' }}>Draft</option>
                        <option value="archived" {{ $statusFilter === 'archived' ? 'selected' : '' }}>Diarsipkan (Archived)</option>
                    </select>
                </div>
                <div class="col-md-2 d-flex gap-2">
                    <button type="submit" class="btn btn-primary w-100">
                        <i class="bi bi-funnel me-1"></i> Filter
                    </button>
                    <a href="{{ route('admin.courses.index') }}" class="btn btn-outline-secondary" title="Reset">
                        <i class="bi bi-arrow-clockwise"></i>
                    </a>
                </div>
            </form>
        </div>
    </div>

    <div class="card border-0 shadow-sm">
        <div class="card-header">
            <h5 class="card-title mb-0 fw-semibold">Daftar Kursus ({{ $courses->total() }})</h5>
        </div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Kursus</th>
                            <th>Pengajar</th>
                            <th>Kategori</th>
                            <th>Harga</th>
                            <th>Konten</th>
                            <th>Status</th>
                            <th class="text-end">Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse ($courses as $course)
                            <tr>
                                <td>
                                    <a href="{{ route('admin.courses.show', $course) }}" class="fw-semibold text-decoration-none">
                                        {{ $course->title }}
                                    </a>
                                    <div class="text-muted small">
                                        {{ $course->code ?? '-' }}
                                        @if ($course->location_name)
                                            &bull; {{ $course->location_name }}
                                        @endif
                                    </div>
                                </td>
                                <td class="small">{{ $course->instructor?->name ?? '-' }}</td>
                                <td class="small">{{ $course->category?->name ?? '-' }}</td>
                                <td class="small fw-semibold">Rp {{ number_format($course->price, 0, ',', '.') }}</td>
                                <td class="small text-muted">
                                    {{ $course->modules_count }} modul &bull; {{ $course->enrollments_count }} siswa &bull; {{ $course->schedules_count }} jadwal
                                </td>
                                <td>
                                    <form action="{{ route('admin.courses.status', $course) }}" method="POST" class="d-flex gap-1 align-items-center">
                                        @csrf
                                        @method('PATCH')
                                        <select name="status" class="form-select form-select-sm" style="width: 145px;" onchange="this.form.submit()">
                                            <option value="active" {{ $course->status === 'active' ? 'selected' : '' }}>Aktif / Published</option>
                                            <option value="draft" {{ $course->status === 'draft' ? 'selected' : '' }}>Draft</option>
                                            <option value="archived" {{ $course->status === 'archived' ? 'selected' : '' }}>Diarsipkan</option>
                                        </select>
                                    </form>
                                </td>
                                <td class="text-end">
                                    <div class="d-inline-flex gap-1">
                                        <a href="{{ route('admin.courses.show', $course) }}" class="btn btn-sm btn-outline-primary">
                                            <i class="bi bi-eye"></i> Detail
                                        </a>
                                        <form
                                            action="{{ route('admin.courses.destroy', $course) }}"
                                            method="POST"
                                            onsubmit="return confirm('Hapus kursus {{ addslashes($course->title) }}? Semua modul dan jadwal terkait ikut terhapus.')"
                                        >
                                            @csrf
                                            @method('DELETE')
                                            <button type="submit" class="btn btn-sm btn-outline-danger" title="Hapus kursus">
                                                <i class="bi bi-trash"></i>
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="7" class="text-center text-muted py-4">
                                    Tidak ada kursus yang sesuai filter.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
        @if ($courses->hasPages())
            <div class="card-footer">
                {{ $courses->links() }}
            </div>
        @endif
    </div>
@endsection
