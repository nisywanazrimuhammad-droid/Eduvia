@extends('adminlte::page')

@section('title', 'Detail Kursus')

@section('content_header')
    <div class="row align-items-center">
        <div class="col-sm-6">
            <h3 class="mb-0 fw-semibold">Detail Kursus</h3>
        </div>
        <div class="col-sm-6">
            <ol class="breadcrumb float-sm-end mb-0">
                <li class="breadcrumb-item"><a href="{{ route('admin.dashboard') }}">Dashboard</a></li>
                <li class="breadcrumb-item"><a href="{{ route('admin.courses.index') }}">Kursus</a></li>
                <li class="breadcrumb-item active" aria-current="page">{{ $course->code ?? $course->title }}</li>
            </ol>
        </div>
    </div>
@endsection

@section('content')
    @include('admin.partials.flash')

    <div class="row g-4">
        <div class="col-lg-5">
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h5 class="card-title mb-0 fw-semibold">Informasi Kursus</h5>
                    <span class="badge {{ $course->status === 'active' ? 'text-bg-success' : ($course->status === 'draft' ? 'text-bg-warning' : 'text-bg-secondary') }}">
                        {{ $course->status === 'active' ? 'Aktif / Published' : ucfirst($course->status) }}
                    </span>
                </div>
                <div class="card-body">
                    <h4 class="fw-bold mb-1">{{ $course->title }}</h4>
                    <p class="text-muted small">{{ $course->description ?? 'Tidak ada deskripsi.' }}</p>

                    <dl class="row small mb-3">
                        <dt class="col-sm-5 text-muted">Kode Kelas</dt>
                        <dd class="col-sm-7"><code>{{ $course->code ?? '-' }}</code></dd>

                        <dt class="col-sm-5 text-muted">Pengajar</dt>
                        <dd class="col-sm-7">{{ $course->instructor?->name ?? '-' }}</dd>

                        <dt class="col-sm-5 text-muted">Kategori</dt>
                        <dd class="col-sm-7">{{ $course->category?->name ?? '-' }}</dd>

                        <dt class="col-sm-5 text-muted">Harga</dt>
                        <dd class="col-sm-7 fw-semibold">Rp {{ number_format($course->price, 0, ',', '.') }}</dd>

                        <dt class="col-sm-5 text-muted">Semester / Ruang</dt>
                        <dd class="col-sm-7">{{ trim(($course->semester ?? '') . ' / ' . ($course->room ?? ''), ' /') ?: '-' }}</dd>

                        <dt class="col-sm-5 text-muted">Lokasi</dt>
                        <dd class="col-sm-7">
                            {{ $course->location_name ?? '-' }}
                            @if ($course->latitude && $course->longitude)
                                <div class="text-muted small">({{ $course->latitude }}, {{ $course->longitude }})</div>
                            @endif
                        </dd>
                    </dl>

                    <form action="{{ route('admin.courses.status', $course) }}" method="POST" class="d-flex gap-2 align-items-center mb-3">
                        @csrf
                        @method('PATCH')
                        <select name="status" class="form-select form-select-sm">
                            <option value="active" {{ $course->status === 'active' ? 'selected' : '' }}>Aktif / Published</option>
                            <option value="draft" {{ $course->status === 'draft' ? 'selected' : '' }}>Draft</option>
                            <option value="archived" {{ $course->status === 'archived' ? 'selected' : '' }}>Diarsipkan (Archived)</option>
                        </select>
                        <button type="submit" class="btn btn-sm btn-primary text-nowrap">
                            Update Status
                        </button>
                    </form>

                    <div class="d-flex justify-content-between pt-2 border-top">
                        <a href="{{ route('admin.courses.index') }}" class="btn btn-sm btn-outline-secondary">
                            <i class="bi bi-arrow-left me-1"></i> Kembali
                        </a>
                        <form
                            action="{{ route('admin.courses.destroy', $course) }}"
                            method="POST"
                            onsubmit="return confirm('Yakin ingin menghapus kursus {{ addslashes($course->title) }}?')"
                        >
                            @csrf
                            @method('DELETE')
                            <button type="submit" class="btn btn-sm btn-outline-danger">
                                <i class="bi bi-trash me-1"></i> Hapus Kursus
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-lg-7">
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-header">
                    <h5 class="card-title mb-0 fw-semibold">Modul Pembelajaran ({{ $course->modules_count }})</h5>
                </div>
                <div class="card-body p-0">
                    <ul class="list-group list-group-flush">
                        @forelse ($course->modules as $module)
                            <li class="list-group-item d-flex justify-content-between align-items-center gap-2">
                                <div class="min-w-0">
                                    <div class="fw-semibold small">{{ $module->sort_order }}. {{ $module->title }}</div>
                                    <div class="text-muted small">{{ $module->duration_label ?? '-' }}</div>
                                    @if (!empty($module->file_url))
                                        <div class="small text-truncate" style="max-width: 360px;">
                                            <a href="{{ $module->file_url }}" target="_blank" rel="noopener noreferrer" class="text-decoration-none">
                                                {{ $module->file_url }}
                                            </a>
                                        </div>
                                    @endif
                                </div>
                                <div class="d-flex align-items-center gap-2 flex-shrink-0">
                                    @if (!empty($module->file_url) && str_starts_with($module->file_url, 'http'))
                                        <a href="{{ $module->file_url }}" target="_blank" rel="noopener noreferrer" class="btn btn-sm btn-outline-primary">
                                            <i class="bi bi-play-btn me-1"></i> {{ $module->type === 'video' ? 'Buka Video' : 'Buka File' }}
                                        </a>
                                    @endif
                                    <span class="badge text-bg-light text-uppercase">{{ $module->type }}</span>
                                </div>
                            </li>
                        @empty
                            <li class="list-group-item text-center text-muted small py-3">Belum ada modul.</li>
                        @endforelse
                    </ul>
                </div>
            </div>

            <div class="card border-0 shadow-sm mb-4">
                <div class="card-header">
                    <h5 class="card-title mb-0 fw-semibold">Jadwal Kelas Live ({{ $course->schedules_count }})</h5>
                </div>
                <div class="card-body p-0">
                    <ul class="list-group list-group-flush">
                        @forelse ($course->schedules as $schedule)
                            <li class="list-group-item d-flex justify-content-between align-items-center gap-2">
                                <div class="min-w-0">
                                    <div class="fw-semibold small">{{ $schedule->title }}</div>
                                    <div class="text-muted small">{{ $schedule->day_of_week }}, {{ $schedule->start_time }} - {{ $schedule->end_time }}</div>
                                </div>
                                @if (!empty($schedule->meeting_url))
                                    <a href="{{ $schedule->meeting_url }}" target="_blank" rel="noopener noreferrer" class="btn btn-sm btn-success flex-shrink-0">
                                        <i class="bi bi-camera-video me-1"></i> Buka Kelas Live
                                    </a>
                                @endif
                            </li>
                        @empty
                            <li class="list-group-item text-center text-muted small py-3">Belum ada jadwal kelas live.</li>
                        @endforelse
                    </ul>
                </div>
            </div>

            <div class="card border-0 shadow-sm">
                <div class="card-header">
                    <h5 class="card-title mb-0 fw-semibold">Siswa Terdaftar ({{ $course->enrollments_count }})</h5>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-sm table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Nama Siswa</th>
                                    <th>Progres</th>
                                    <th>Status</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse ($course->enrollments as $enrollment)
                                    <tr>
                                        <td class="small">{{ $enrollment->student?->name ?? '-' }}</td>
                                        <td class="small">{{ $enrollment->progress_percent }}%</td>
                                        <td>
                                            <span class="badge text-bg-{{ $enrollment->status === 'completed' ? 'success' : 'primary' }}">
                                                {{ ucfirst($enrollment->status) }}
                                            </span>
                                        </td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="3" class="text-center text-muted py-3 small">Belum ada siswa terdaftar.</td>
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
