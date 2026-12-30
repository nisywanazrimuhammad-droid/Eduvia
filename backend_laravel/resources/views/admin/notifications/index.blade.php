@extends('adminlte::page')

@section('title', 'Push Notification')

@section('content_header')
    <div class="row align-items-center">
        <div class="col-sm-6">
            <h3 class="mb-0 fw-semibold">Kirim Push Notification (FCM)</h3>
        </div>
        <div class="col-sm-6">
            <ol class="breadcrumb float-sm-end mb-0">
                <li class="breadcrumb-item"><a href="{{ route('admin.dashboard') }}">Dashboard</a></li>
                <li class="breadcrumb-item active" aria-current="page">Push Notification</li>
            </ol>
        </div>
    </div>
@endsection

@section('content')
    @include('admin.partials.flash')

    <div class="row g-4">
        {{-- Broadcast Form --}}
        <div class="col-lg-5">
            <div class="card border-0 shadow-sm">
                <div class="card-header">
                    <h5 class="card-title mb-0 fw-semibold">
                        <i class="bi bi-send me-1"></i> Kirim Notifikasi Baru
                    </h5>
                </div>
                <div class="card-body">
                    <form action="{{ route('admin.notifications.send') }}" method="POST">
                        @csrf

                        <div class="mb-3">
                            <label for="target_type" class="form-label small fw-semibold">Target Penerima <span class="text-danger">*</span></label>
                            <select name="target_type" id="target_type" class="form-select @error('target_type') is-invalid @enderror" required>
                                <option value="all" {{ old('target_type', 'all') === 'all' ? 'selected' : '' }}>Semua Pengajar &amp; Siswa</option>
                                <option value="instructor" {{ old('target_type') === 'instructor' ? 'selected' : '' }}>Semua Pengajar (Instructor)</option>
                                <option value="student" {{ old('target_type') === 'student' ? 'selected' : '' }}>Semua Siswa (Student)</option>
                                <option value="specific" {{ old('target_type') === 'specific' ? 'selected' : '' }}>Pengguna Tertentu</option>
                            </select>
                            @error('target_type')
                                <div class="invalid-feedback">{{ $message }}</div>
                            @enderror
                        </div>

                        <div class="mb-3" id="specific-user-group">
                            <label for="user_id" class="form-label small fw-semibold">Pilih Pengguna</label>
                            <select name="user_id" id="user_id" class="form-select @error('user_id') is-invalid @enderror">
                                <option value="">-- Pilih pengguna --</option>
                                @foreach ($users as $recipient)
                                    <option value="{{ $recipient->id }}" {{ (string) old('user_id') === (string) $recipient->id ? 'selected' : '' }}>
                                        {{ $recipient->name }} ({{ $recipient->email }}) — {{ $recipient->role?->name }}
                                    </option>
                                @endforeach
                            </select>
                            @error('user_id')
                                <div class="invalid-feedback">{{ $message }}</div>
                            @enderror
                        </div>

                        <div class="mb-3">
                            <label for="category" class="form-label small fw-semibold">Kategori Notifikasi <span class="text-danger">*</span></label>
                            <select name="category" id="category" class="form-select @error('category') is-invalid @enderror" required>
                                @foreach ($categories as $key => $label)
                                    <option value="{{ $key }}" {{ old('category', 'general') === $key ? 'selected' : '' }}>
                                        {{ $label }}
                                    </option>
                                @endforeach
                            </select>
                            @error('category')
                                <div class="invalid-feedback">{{ $message }}</div>
                            @enderror
                        </div>

                        <div class="mb-3">
                            <label for="title" class="form-label small fw-semibold">Judul Notifikasi <span class="text-danger">*</span></label>
                            <input
                                type="text"
                                name="title"
                                id="title"
                                class="form-control @error('title') is-invalid @enderror"
                                value="{{ old('title') }}"
                                placeholder="Contoh: Pembaruan Jadwal Mengajar"
                                maxlength="150"
                                required
                            >
                            @error('title')
                                <div class="invalid-feedback">{{ $message }}</div>
                            @enderror
                        </div>

                        <div class="mb-4">
                            <label for="body" class="form-label small fw-semibold">Isi Pesan <span class="text-danger">*</span></label>
                            <textarea
                                name="body"
                                id="body"
                                rows="4"
                                class="form-control @error('body') is-invalid @enderror"
                                placeholder="Tuliskan pesan pengumuman atau informasi penting..."
                                maxlength="1000"
                                required
                            >{{ old('body') }}</textarea>
                            @error('body')
                                <div class="invalid-feedback">{{ $message }}</div>
                            @enderror
                        </div>

                        <div class="d-grid">
                            <button type="submit" class="btn btn-primary">
                                <i class="bi bi-bell-fill me-1"></i> Simpan &amp; Kirim Push Notification
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        {{-- Recent Notifications Log --}}
        <div class="col-lg-7">
            <div class="card border-0 shadow-sm mb-3">
                <div class="card-body">
                    <form method="GET" action="{{ route('admin.notifications.index') }}" class="row g-2 align-items-end">
                        <div class="col-md-5">
                            <label for="search" class="form-label small fw-semibold">Cari Riwayat</label>
                            <input
                                type="text"
                                id="search"
                                name="search"
                                class="form-control"
                                value="{{ $search }}"
                                placeholder="Judul, isi pesan, atau penerima..."
                            >
                        </div>
                        <div class="col-md-4">
                            <label for="filter_category" class="form-label small fw-semibold">Kategori</label>
                            <select name="category" id="filter_category" class="form-select">
                                <option value="all" {{ $categoryFilter === 'all' ? 'selected' : '' }}>Semua Kategori</option>
                                @foreach ($categories as $key => $label)
                                    <option value="{{ $key }}" {{ $categoryFilter === $key ? 'selected' : '' }}>
                                        {{ $label }}
                                    </option>
                                @endforeach
                            </select>
                        </div>
                        <div class="col-md-3 d-flex gap-2">
                            <button type="submit" class="btn btn-primary w-100">Filter</button>
                            <a href="{{ route('admin.notifications.index') }}" class="btn btn-outline-secondary" title="Reset">
                                <i class="bi bi-arrow-clockwise"></i>
                            </a>
                        </div>
                    </form>
                </div>
            </div>

            <div class="card border-0 shadow-sm">
                <div class="card-header">
                    <h5 class="card-title mb-0 fw-semibold">Riwayat Notifikasi ({{ $notifications->total() }})</h5>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Penerima</th>
                                    <th>Notifikasi</th>
                                    <th>Kategori</th>
                                    <th>Status / Waktu</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse ($notifications as $notification)
                                    <tr>
                                        <td class="small">
                                            <div class="fw-semibold">{{ $notification->user?->name ?? '-' }}</div>
                                            <div class="text-muted">{{ $notification->user?->role?->name ?? '-' }}</div>
                                        </td>
                                        <td class="small">
                                            <div class="fw-semibold">{{ $notification->title }}</div>
                                            <div class="text-muted">{{ \Illuminate\Support\Str::limit($notification->body, 90) }}</div>
                                        </td>
                                        <td>
                                            <span class="badge text-bg-info">{{ $notification->category }}</span>
                                        </td>
                                        <td class="small">
                                            <span class="badge text-bg-{{ $notification->is_read ? 'secondary' : 'success' }}">
                                                {{ $notification->is_read ? 'Dibaca' : 'Terkirim' }}
                                            </span>
                                            <div class="text-muted mt-1">
                                                {{ ($notification->sent_at ?? $notification->created_at)?->format('d M Y H:i') }}
                                            </div>
                                        </td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="4" class="text-center text-muted py-4">
                                            Belum ada riwayat notifikasi.
                                        </td>
                                    </tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
                @if ($notifications->hasPages())
                    <div class="card-footer">
                        {{ $notifications->links() }}
                    </div>
                @endif
            </div>
        </div>
    </div>
@endsection

@section('js')
    <script>
        (function () {
            const targetSelect = document.getElementById('target_type');
            const userGroup = document.getElementById('specific-user-group');
            const userSelect = document.getElementById('user_id');

            function syncSpecificVisibility() {
                if (!targetSelect || !userGroup || !userSelect) {
                    return;
                }
                const isSpecific = targetSelect.value === 'specific';
                userGroup.style.display = isSpecific ? '' : 'none';
                userSelect.required = isSpecific;
            }

            if (targetSelect) {
                targetSelect.addEventListener('change', syncSpecificVisibility);
                syncSpecificVisibility();
            }
        })();
    </script>
@endsection
