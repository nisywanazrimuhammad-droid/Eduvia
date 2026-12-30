@extends('adminlte::page')

@section('title', 'Jadwal Mengajar')

@section('content_header')
    <div class="row align-items-center">
        <div class="col-sm-6">
            <h3 class="mb-0 fw-semibold">Jadwal Mengajar</h3>
        </div>
        <div class="col-sm-6">
            <ol class="breadcrumb float-sm-end mb-0">
                <li class="breadcrumb-item"><a href="{{ route('admin.dashboard') }}">Dashboard</a></li>
                <li class="breadcrumb-item active" aria-current="page">Jadwal Mengajar</li>
            </ol>
        </div>
    </div>
@endsection

@section('content')
    @include('admin.partials.flash')

    <div class="card border-0 shadow-sm mb-3">
        <div class="card-header d-flex justify-content-between align-items-center">
            <h5 class="card-title mb-0 fw-semibold">
                <i class="bi bi-camera-video me-1 text-primary"></i> Tambah Jadwal &amp; Ruang Kelas Live
            </h5>
            <button
                class="btn btn-sm btn-outline-primary"
                type="button"
                data-bs-toggle="collapse"
                data-bs-target="#createScheduleCollapse"
                aria-expanded="{{ $errors->any() ? 'true' : 'false' }}"
                aria-controls="createScheduleCollapse"
            >
                <i class="bi bi-plus-lg me-1"></i> Form Jadwal Baru
            </button>
        </div>
        <div class="collapse {{ $errors->any() ? 'show' : '' }}" id="createScheduleCollapse">
            <div class="card-body border-top">
                <form method="POST" action="{{ route('admin.schedules.store') }}" class="row g-3">
                    @csrf
                    <div class="col-md-4">
                        <label for="course_id" class="form-label small fw-semibold">Kursus <span class="text-danger">*</span></label>
                        <select name="course_id" id="course_id" class="form-select @error('course_id') is-invalid @enderror" required>
                            <option value="">-- Pilih Kursus --</option>
                            @foreach ($courses as $course)
                                <option value="{{ $course->id }}" {{ (string) old('course_id') === (string) $course->id ? 'selected' : '' }}>
                                    {{ $course->title }} ({{ $course->instructor?->name ?? 'Pengajar' }})
                                </option>
                            @endforeach
                        </select>
                        @error('course_id')
                            <div class="invalid-feedback">{{ $message }}</div>
                        @enderror
                    </div>

                    <div class="col-md-4">
                        <label for="title" class="form-label small fw-semibold">Judul Sesi <span class="text-danger">*</span></label>
                        <input
                            type="text"
                            id="title"
                            name="title"
                            class="form-control @error('title') is-invalid @enderror"
                            value="{{ old('title') }}"
                            placeholder="Contoh: Kelas Live Pertemuan 1"
                            required
                        >
                        @error('title')
                            <div class="invalid-feedback">{{ $message }}</div>
                        @enderror
                    </div>

                    <div class="col-md-4">
                        <label for="create_day_of_week" class="form-label small fw-semibold">Hari <span class="text-danger">*</span></label>
                        <select name="day_of_week" id="create_day_of_week" class="form-select @error('day_of_week') is-invalid @enderror" required>
                            @foreach ($days as $day)
                                <option value="{{ $day }}" {{ old('day_of_week') === $day ? 'selected' : '' }}>{{ $day }}</option>
                            @endforeach
                        </select>
                        @error('day_of_week')
                            <div class="invalid-feedback">{{ $message }}</div>
                        @enderror
                    </div>

                    <div class="col-md-2">
                        <label for="start_time" class="form-label small fw-semibold">Jam Mulai <span class="text-danger">*</span></label>
                        <input
                            type="time"
                            id="start_time"
                            name="start_time"
                            class="form-control @error('start_time') is-invalid @enderror"
                            value="{{ old('start_time', '08:00') }}"
                            required
                        >
                        @error('start_time')
                            <div class="invalid-feedback">{{ $message }}</div>
                        @enderror
                    </div>

                    <div class="col-md-2">
                        <label for="end_time" class="form-label small fw-semibold">Jam Selesai <span class="text-danger">*</span></label>
                        <input
                            type="time"
                            id="end_time"
                            name="end_time"
                            class="form-control @error('end_time') is-invalid @enderror"
                            value="{{ old('end_time', '10:00') }}"
                            required
                        >
                        @error('end_time')
                            <div class="invalid-feedback">{{ $message }}</div>
                        @enderror
                    </div>

                    <div class="col-md-2">
                        <label for="is_offline" class="form-label small fw-semibold">Mode Kelas</label>
                        <select name="is_offline" id="is_offline" class="form-select">
                            <option value="0" {{ old('is_offline', '0') === '0' ? 'selected' : '' }}>Online (Kelas Live)</option>
                            <option value="1" {{ old('is_offline') === '1' ? 'selected' : '' }}>Tatap Muka (Offline)</option>
                        </select>
                    </div>

                    <div class="col-md-3">
                        <label for="room" class="form-label small fw-semibold">Ruang / Keterangan</label>
                        <input
                            type="text"
                            id="room"
                            name="room"
                            class="form-control @error('room') is-invalid @enderror"
                            value="{{ old('room') }}"
                            placeholder="Jitsi Meet / Lab 1"
                        >
                    </div>

                    <div class="col-md-3">
                        <label for="location_name" class="form-label small fw-semibold">Lokasi</label>
                        <input
                            type="text"
                            id="location_name"
                            name="location_name"
                            class="form-control @error('location_name') is-invalid @enderror"
                            value="{{ old('location_name') }}"
                            placeholder="Online / Gedung Kampus"
                        >
                    </div>

                    <div class="col-md-9">
                        <label for="meeting_url" class="form-label small fw-semibold">Link Kelas Live Jitsi Meet (Opsional)</label>
                        <input
                            type="url"
                            id="meeting_url"
                            name="meeting_url"
                            class="form-control @error('meeting_url') is-invalid @enderror"
                            value="{{ old('meeting_url') }}"
                            placeholder="Kosongkan untuk generate link Jitsi Meet otomatis (https://meet.jit.si/EduVia-...)"
                        >
                        <div class="form-text">
                            Jika dikosongkan, sistem akan otomatis membuatkan link ruang Jitsi Meet yang unik untuk jadwal ini.
                        </div>
                        @error('meeting_url')
                            <div class="invalid-feedback">{{ $message }}</div>
                        @enderror
                    </div>

                    <div class="col-md-3 d-flex align-items-end">
                        <button type="submit" class="btn btn-primary w-100">
                            <i class="bi bi-save me-1"></i> Simpan Jadwal
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <div class="card border-0 shadow-sm mb-3">
        <div class="card-body">
            <form method="GET" action="{{ route('admin.schedules.index') }}" class="row g-2 align-items-end">
                <div class="col-md-5">
                    <label for="search" class="form-label small fw-semibold">Cari Jadwal / Kelas</label>
                    <input
                        type="text"
                        id="search"
                        name="search"
                        class="form-control"
                        value="{{ $search }}"
                        placeholder="Topik, ruang, lokasi, link Jitsi, kursus, atau pengajar..."
                    >
                </div>
                <div class="col-md-3">
                    <label for="day_of_week" class="form-label small fw-semibold">Hari</label>
                    <select name="day_of_week" id="day_of_week" class="form-select">
                        <option value="all" {{ $dayFilter === 'all' ? 'selected' : '' }}>Semua Hari</option>
                        @foreach ($days as $day)
                            <option value="{{ $day }}" {{ $dayFilter === $day ? 'selected' : '' }}>{{ $day }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-md-2">
                    <label for="mode" class="form-label small fw-semibold">Mode</label>
                    <select name="mode" id="mode" class="form-select">
                        <option value="all" {{ $modeFilter === 'all' ? 'selected' : '' }}>Semua</option>
                        <option value="offline" {{ $modeFilter === 'offline' ? 'selected' : '' }}>Tatap Muka (Offline)</option>
                        <option value="online" {{ $modeFilter === 'online' ? 'selected' : '' }}>Daring (Online)</option>
                    </select>
                </div>
                <div class="col-md-2 d-flex gap-2">
                    <button type="submit" class="btn btn-primary w-100">
                        <i class="bi bi-funnel me-1"></i> Filter
                    </button>
                    <a href="{{ route('admin.schedules.index') }}" class="btn btn-outline-secondary" title="Reset">
                        <i class="bi bi-arrow-clockwise"></i>
                    </a>
                </div>
            </form>
        </div>
    </div>

    <div class="card border-0 shadow-sm">
        <div class="card-header">
            <h5 class="card-title mb-0 fw-semibold">Daftar Jadwal ({{ $schedules->total() }})</h5>
        </div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Sesi / Kursus</th>
                            <th>Pengajar</th>
                            <th>Hari &amp; Jam</th>
                            <th>Lokasi / Ruang</th>
                            <th>Mode</th>
                            <th>Kelas Live (Jitsi Meet)</th>
                            <th class="text-end">Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse ($schedules as $schedule)
                            <tr>
                                <td>
                                    <div class="fw-semibold">{{ $schedule->title }}</div>
                                    <div class="text-muted small">{{ $schedule->course?->title ?? '-' }}</div>
                                </td>
                                <td class="small">{{ $schedule->instructor?->name ?? '-' }}</td>
                                <td class="small">
                                    <span class="fw-semibold">{{ $schedule->day_of_week }}</span>
                                    <div class="text-muted">{{ $schedule->start_time }} - {{ $schedule->end_time }}</div>
                                </td>
                                <td class="small">
                                    <div>{{ $schedule->room ?? '-' }}</div>
                                    @if ($schedule->location_name)
                                        <div class="text-muted">{{ $schedule->location_name }}</div>
                                    @endif
                                </td>
                                <td>
                                    @if ($schedule->is_offline)
                                        <span class="badge text-bg-info">Tatap Muka</span>
                                    @else
                                        <span class="badge text-bg-secondary">Online</span>
                                    @endif
                                </td>
                                <td class="small">
                                    @if (!empty($schedule->meeting_url))
                                        <div class="text-truncate mb-1" style="max-width: 240px;" title="{{ $schedule->meeting_url }}">
                                            <a href="{{ $schedule->meeting_url }}" target="_blank" rel="noopener noreferrer" class="text-decoration-none">
                                                {{ $schedule->meeting_url }}
                                            </a>
                                        </div>
                                        <a
                                            href="{{ $schedule->meeting_url }}"
                                            target="_blank"
                                            rel="noopener noreferrer"
                                            class="btn btn-sm btn-success"
                                        >
                                            <i class="bi bi-camera-video me-1"></i> Buka Kelas Live
                                        </a>
                                    @else
                                        <span class="text-muted">-</span>
                                    @endif
                                </td>
                                <td class="text-end">
                                    <form
                                        action="{{ route('admin.schedules.destroy', $schedule) }}"
                                        method="POST"
                                        onsubmit="return confirm('Yakin ingin menghapus jadwal {{ addslashes($schedule->title) }}?')"
                                    >
                                        @csrf
                                        @method('DELETE')
                                        <button type="submit" class="btn btn-sm btn-outline-danger">
                                            <i class="bi bi-trash me-1"></i> Hapus
                                        </button>
                                    </form>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="7" class="text-center text-muted py-4">
                                    Tidak ada jadwal yang sesuai filter.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
        @if ($schedules->hasPages())
            <div class="card-footer">
                {{ $schedules->links() }}
            </div>
        @endif
    </div>
@endsection
