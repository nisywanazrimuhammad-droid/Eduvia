@extends('admin.layouts.app')

@section('title', 'Materi Video')
@section('page_title', 'Materi Video: ' . $course->title)

@section('content')
<div class="mb-3 d-flex justify-content-between align-items-center">
    <a href="{{ route('admin.courses.index') }}" class="btn btn-sm btn-outline-secondary">
        <i class="bi bi-arrow-left me-1"></i> Kembali ke Kursus
    </a>
</div>

<div class="row g-4">
    <div class="col-lg-4">
        <div class="card p-4">
            <h6 class="fw-bold mb-3">Tambah Materi Video</h6>
            <form method="POST" action="{{ route('admin.courses.lessons.store', $course->id) }}">
                @csrf
                <div class="mb-3">
                    <label class="form-label small fw-semibold">Judul Materi</label>
                    <input type="text" name="title" class="form-control" required>
                </div>
                <div class="mb-3">
                    <label class="form-label small fw-semibold">URL Video</label>
                    <input type="text" name="video_url" class="form-control" placeholder="https://...">
                </div>
                <div class="row g-2 mb-3">
                    <div class="col-6">
                        <label class="form-label small fw-semibold">Urutan</label>
                        <input type="number" name="order_index" value="{{ $course->lessons->count() + 1 }}" min="1" class="form-control" required>
                    </div>
                    <div class="col-6">
                        <label class="form-label small fw-semibold">Durasi (detik)</label>
                        <input type="number" name="duration_seconds" value="300" min="0" class="form-control">
                    </div>
                </div>
                <div class="mb-3">
                    <label class="form-label small fw-semibold">Deskripsi</label>
                    <textarea name="description" rows="2" class="form-control"></textarea>
                </div>
                <div class="form-check mb-2">
                    <input type="checkbox" name="is_preview" value="1" class="form-check-input" id="isPreview">
                    <label class="form-check-label small" for="isPreview">Gratis Preview</label>
                </div>
                <div class="form-check mb-3">
                    <input type="checkbox" name="is_published" value="1" class="form-check-input" id="isPublished" checked>
                    <label class="form-check-label small" for="isPublished">Publikasikan</label>
                </div>
                <button type="submit" class="btn btn-tosca w-100">Simpan Materi</button>
            </form>
        </div>
    </div>

    <div class="col-lg-8">
        <div class="card p-4">
            <h6 class="fw-bold mb-3">Daftar Materi ({{ $course->lessons->count() }})</h6>
            <div class="table-responsive">
                <table class="table table-hover align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>#</th>
                            <th>Judul</th>
                            <th>Durasi</th>
                            <th>Status</th>
                            <th>Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($course->lessons as $lesson)
                        <tr>
                            <td>{{ $lesson->order_index }}</td>
                            <td>
                                <div class="fw-semibold">{{ $lesson->title }}</div>
                                <small class="text-muted">{{ $lesson->video_url ?? '-' }}</small>
                            </td>
                            <td>{{ $lesson->duration_seconds }} dtk</td>
                            <td>
                                @if($lesson->is_preview)
                                    <span class="badge bg-info text-dark">Preview</span>
                                @endif
                                <span class="badge {{ $lesson->is_published ? 'bg-success' : 'bg-secondary' }}">
                                    {{ $lesson->is_published ? 'Published' : 'Draft' }}
                                </span>
                            </td>
                            <td>
                                <form method="POST" action="{{ route('admin.lessons.destroy', $lesson->id) }}" onsubmit="return confirm('Hapus materi ini?')">
                                    @csrf @method('DELETE')
                                    <button class="btn btn-sm btn-outline-danger">Hapus</button>
                                </form>
                            </td>
                        </tr>
                        @empty
                        <tr>
                            <td colspan="5" class="text-center text-muted py-4">Belum ada materi video untuk kursus ini.</td>
                        </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>
@endsection
