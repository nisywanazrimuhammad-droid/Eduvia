@extends('adminlte::auth.auth-page', ['authType' => 'login'])

@section('title', 'Login Admin — EduVia Mitra Pengajar')

@section('auth_header')
    <span class="fw-semibold">Masuk ke Panel Administrator</span>
@endsection

@section('auth_body')
    @if (session('success'))
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            {{ session('success') }}
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    @endif

    @if (session('error'))
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            {{ session('error') }}
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    @endif

    <form action="{{ route('admin.login.post') }}" method="POST" novalidate>
        @csrf

        <div class="mb-3">
            <label for="email" class="form-label small fw-semibold">Email Admin</label>
            <div class="input-group">
                <input
                    type="email"
                    name="email"
                    id="email"
                    class="form-control @error('email') is-invalid @enderror"
                    value="{{ old('email') }}"
                    placeholder="admin@eduvia.id"
                    required
                    autofocus
                >
                <span class="input-group-text">
                    <i class="bi bi-envelope"></i>
                </span>
                @error('email')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror
            </div>
        </div>

        <div class="mb-3">
            <label for="password" class="form-label small fw-semibold">Kata Sandi</label>
            <div class="input-group">
                <input
                    type="password"
                    name="password"
                    id="password"
                    class="form-control @error('password') is-invalid @enderror"
                    placeholder="Masukkan kata sandi"
                    required
                >
                <span class="input-group-text">
                    <i class="bi bi-lock-fill"></i>
                </span>
                @error('password')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror
            </div>
        </div>

        <div class="row align-items-center">
            <div class="col-6">
                <div class="form-check">
                    <input
                        class="form-check-input"
                        type="checkbox"
                        name="remember"
                        id="remember"
                        {{ old('remember') ? 'checked' : '' }}
                    >
                    <label class="form-check-label small" for="remember">
                        Ingat saya
                    </label>
                </div>
            </div>
            <div class="col-6 d-grid">
                <button type="submit" class="btn btn-primary">
                    <i class="bi bi-box-arrow-in-right me-1"></i> Masuk
                </button>
            </div>
        </div>
    </form>
@endsection

@section('auth_footer')
    <div class="text-center small text-muted">
        <i class="bi bi-shield-lock me-1"></i>
        Akses terbatas hanya untuk Administrator EduVia.
    </div>
@endsection
