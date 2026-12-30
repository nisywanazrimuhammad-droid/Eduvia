@extends('admin.layouts.app')

@section('title', 'Kursus & Materi')
@section('page_title', 'Manajemen Kursus & Materi Video')

@section('content')
<div class="d-flex justify-content-end mb-3">
    <button class="btn btn-tosca" data-bs-toggle="modal" data-bs-target="#addCourseModal">
        <i class="bi bi-plus-lg me-1"></i> Tambah Kursus
    </button>
</div>

<div class="card p-4">
    <div class="table-responsive">
        <table class="table table-hover align-middle">
            <thead class="table-light">
                <tr>
                    <th>Judul</th>
                    <th>Kategori</th>
                    <th>Instruktur</th>
                    <th>Harga</th>
                    <th>Materi</th>
                    <th>Status</th>
                    <th>Aksi</th>
                </tr>
            </thead>
            <tbody>
                @forelse($courses as $course)
                <tr>
                    <td class="fw-semibold">{{ $course->title }}</td>
                    <td><span class="badge bg-tosca-soft text-tosca">{{ $course->category?->name ?? '-' }}</span></td>
                    <td>{{ $course->instructor }}</td>
                    <td>Rp {{ number_format((float) $course->price, 0, ',', '.') }}</td>
                    <td>
                        <a href="{{ route('admin.courses.lessons', $course->id) }}" class="btn btn-sm btn-outline-primary">
                            <i class="bi bi-play-btn me-1"></i> {{ $course->lessons_count }} Video
                        </a>
                    </td>
                    <td>
                        <span class="badge {{ $course->is_available ? 'bg-success' : 'bg-secondary' }}">
                            {{ $course->is_available ? 'Tersedia' : 'Segera Hadir' }}
                        </span>
                    </td>
                    <td class="d-flex gap-1">
                        <button class="btn btn-sm btn-outline-warning" data-bs-toggle="modal" data-bs-target="#editCourse{{ $course->id }}">Edit</button>
                        <form method="POST" action="{{ route('admin.courses.destroy', $course->id) }}" onsubmit="return confirm('Arsipkan kursus ini?')">
                            @csrf
                            @method('DELETE')
                            <button class="btn btn-sm btn-outline-danger">Hapus</button>
                        </form>
                    </td>
                </tr>

                <div class="modal fade" id="editCourse{{ $course->id }}" tabindex="-1">
                    <div class="modal-dialog modal-lg">
                        <form method="POST" action="{{ route('admin.courses.update', $course->id) }}" class="modal-content">
                            @csrf @method('PUT')
                            <div class="modal-header">
                                <h6 class="modal-title fw-bold">Edit Kursus</h6>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body row g-3">
                                <div class="col-md-6">
                                    <label class="form-label small fw-semibold">Judul</label>
                                    <input type="text" name="title" value="{{ $course->title }}" class="form-control" required>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label small fw-semibold">Kategori</label>
                                    <select name="category_id" class="form-select" required>
                                        @foreach($categories as $cat)
                                            <option value="{{ $cat->id }}" @selected($course->category_id === $cat->id)>{{ $cat->name }}</option>
                                        @endforeach
                                    </select>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label small fw-semibold">Instruktur</label>
                                    <input type="text" name="instructor" value="{{ $course->instructor }}" class="form-control" required>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label small fw-semibold">Harga (Rp)</label>
                                    <input type="number" name="price" value="{{ (int) $course->price }}" class="form-control" required>
                                </div>
                                <div class="col-12">
                                    <label class="form-label small fw-semibold">Deskripsi</label>
                                    <textarea name="description" rows="3" class="form-control" required>{{ $course->description }}</textarea>
                                </div>
                                <div class="col-md-6">
                                    <div class="form-check">
                                        <input type="checkbox" name="is_available" value="1" class="form-check-input" @checked($course->is_available)>
                                        <label class="form-check-label small">Tersedia untuk dibeli</label>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="form-check">
                                        <input type="checkbox" name="is_popular" value="1" class="form-check-input" @checked($course->is_popular)>
                                        <label class="form-check-label small">Tandai Kelas Populer</label>
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer">
                                <button type="submit" class="btn btn-tosca">Simpan Perubahan</button>
                            </div>
                        </form>
                    </div>
                </div>
                @empty
                <tr>
                    <td colspan="7" class="text-center text-muted py-4">Belum ada kursus.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>
    {{ $courses->links('pagination::bootstrap-5') }}
</div>

<div class="modal fade" id="addCourseModal" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <form method="POST" action="{{ route('admin.courses.store') }}" class="modal-content">
            @csrf
            <div class="modal-header">
                <h6 class="modal-title fw-bold">Tambah Kursus Baru</h6>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body row g-3">
                <div class="col-md-6">
                    <label class="form-label small fw-semibold">Judul Kursus</label>
                    <input type="text" name="title" class="form-control" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label small fw-semibold">Kategori</label>
                    <select name="category_id" class="form-select" required>
                        @foreach($categories as $cat)
                            <option value="{{ $cat->id }}">{{ $cat->name }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-md-6">
                    <label class="form-label small fw-semibold">Instruktur</label>
                    <input type="text" name="instructor" class="form-control" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label small fw-semibold">Harga (Rp)</label>
                    <input type="number" name="price" class="form-control" required>
                </div>
                <div class="col-12">
                    <label class="form-label small fw-semibold">Deskripsi</label>
                    <textarea name="description" rows="3" class="form-control" required></textarea>
                </div>
                <div class="col-md-6">
                    <div class="form-check">
                        <input type="checkbox" name="is_available" value="1" class="form-check-input" checked>
                        <label class="form-check-label small">Tersedia untuk dibeli</label>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="form-check">
                        <input type="checkbox" name="is_popular" value="1" class="form-check-input">
                        <label class="form-check-label small">Tandai Kelas Populer</label>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="submit" class="btn btn-tosca">Simpan Kursus</button>
            </div>
        </form>
    </div>
</div>
@endsection
