@extends('admin.layouts.app')

@section('title', 'Daftar Pelajar')
@section('page_title', 'Manajemen Pelajar & FCM Token')

@section('content')
<div class="card p-4">
    <div class="table-responsive">
        <table class="table table-hover align-middle">
            <thead class="table-light">
                <tr>
                    <th>Nama Mahasiswa</th>
                    <th>NIM</th>
                    <th>Fakultas / Jurusan</th>
                    <th>Email</th>
                    <th>Token FCM</th>
                    <th>Status</th>
                    <th>Aksi</th>
                </tr>
            </thead>
            <tbody>
                @forelse($students as $student)
                <tr>
                    <td class="fw-semibold">{{ $student->name }}</td>
                    <td>{{ $student->nim ?? '-' }}</td>
                    <td>
                        <div>{{ $student->fakultas ?? '-' }}</div>
                        <small class="text-muted">{{ $student->jurusan ?? '-' }}</small>
                    </td>
                    <td>{{ $student->email }}</td>
                    <td>
                        @if($student->deviceTokens->isNotEmpty())
                            <span class="badge bg-success"><i class="bi bi-phone me-1"></i>Aktif ({{ $student->deviceTokens->count() }})</span>
                        @else
                            <span class="badge bg-secondary">Belum Terdaftar</span>
                        @endif
                    </td>
                    <td>
                        <span class="badge {{ $student->is_active ? 'bg-success' : 'bg-danger' }}">
                            {{ $student->is_active ? 'Aktif' : 'Nonaktif' }}
                        </span>
                    </td>
                    <td>
                        <form method="POST" action="{{ route('admin.users.toggle-active', $student->id) }}">
                            @csrf
                            @method('PATCH')
                            <button class="btn btn-sm {{ $student->is_active ? 'btn-outline-danger' : 'btn-outline-success' }}">
                                {{ $student->is_active ? 'Nonaktifkan' : 'Aktifkan' }}
                            </button>
                        </form>
                    </td>
                </tr>
                @empty
                <tr>
                    <td colspan="7" class="text-center text-muted py-4">Belum ada data pelajar terdaftar.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>
    {{ $students->links('pagination::bootstrap-5') }}
</div>
@endsection
