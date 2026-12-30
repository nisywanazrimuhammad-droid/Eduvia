@extends('admin.layouts.app')

@section('title', 'Notifikasi')
@section('page_title', 'Kirim & Riwayat Notifikasi')

@section('content')
<div class="row g-4">
    <div class="col-lg-4">
        <div class="card p-4">
            <h6 class="fw-bold mb-3">Kirim Notifikasi ke Pelajar</h6>
            <form method="POST" action="{{ route('admin.notifications.store') }}">
                @csrf
                <div class="mb-3">
                    <label class="form-label small fw-semibold">Target Penerima</label>
                    <select name="target" class="form-select" required>
                        <option value="all">Semua Pelajar Aktif</option>
                        @foreach($students as $student)
                            <option value="{{ $student->id }}">{{ $student->name }} ({{ $student->nim ?? $student->email }})</option>
                        @endforeach
                    </select>
                </div>
                <div class="mb-3">
                    <label class="form-label small fw-semibold">Tipe Notifikasi</label>
                    <select name="type" class="form-select" required>
                        <option value="general">Umum</option>
                        <option value="promo">Promo</option>
                        <option value="course">Kursus</option>
                        <option value="payment">Pembayaran</option>
                        <option value="shipment">Pengiriman</option>
                    </select>
                </div>
                <div class="mb-3">
                    <label class="form-label small fw-semibold">Judul</label>
                    <input type="text" name="title" class="form-control" placeholder="Info Kelas Terbaru" required>
                </div>
                <div class="mb-3">
                    <label class="form-label small fw-semibold">Isi Pesan</label>
                    <textarea name="body" rows="4" class="form-control" placeholder="Tulis pesan notifikasi..." required></textarea>
                </div>
                <button type="submit" class="btn btn-tosca w-100">
                    <i class="bi bi-send me-1"></i> Kirim Notifikasi
                </button>
            </form>
        </div>
    </div>

    <div class="col-lg-8">
        <div class="card p-4">
            <h6 class="fw-bold mb-3">Riwayat Notifikasi Terkirim</h6>
            <div class="table-responsive">
                <table class="table table-hover align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>Penerima</th>
                            <th>Judul &amp; Pesan</th>
                            <th>Tipe</th>
                            <th>Status Baca</th>
                            <th>Waktu</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($notifications as $notif)
                        <tr>
                            <td>{{ $notif->user?->name ?? 'Global' }}</td>
                            <td>
                                <div class="fw-semibold">{{ $notif->title }}</div>
                                <small class="text-muted">{{ $notif->body }}</small>
                            </td>
                            <td><span class="badge bg-tosca-soft text-tosca">{{ $notif->type }}</span></td>
                            <td>
                                <span class="badge {{ $notif->is_read ? 'bg-success' : 'bg-secondary' }}">
                                    {{ $notif->is_read ? 'Dibaca' : 'Belum' }}
                                </span>
                            </td>
                            <td class="small text-muted">{{ $notif->created_at?->format('d M Y H:i') }}</td>
                        </tr>
                        @empty
                        <tr>
                            <td colspan="5" class="text-center text-muted py-4">Belum ada notifikasi terkirim.</td>
                        </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
            {{ $notifications->links('pagination::bootstrap-5') }}
        </div>
    </div>
</div>
@endsection
