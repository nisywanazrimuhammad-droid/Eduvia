<!doctype html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Login Admin — EDUVIA</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <style>
        body {
            background: linear-gradient(135deg, #2A8B97 0%, #1F6E78 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .login-card { max-width: 420px; width: 100%; border-radius: 18px; border: 0; }
        .btn-tosca { background-color: #2A8B97; border-color: #2A8B97; color: #fff; }
        .btn-tosca:hover { background-color: #1F6E78; border-color: #1F6E78; color: #fff; }
    </style>
</head>
<body class="p-3">
<div class="card shadow-lg login-card p-4">
    <div class="text-center mb-4">
        <div class="d-inline-flex align-items-center justify-content-center rounded-circle mb-2" style="width:60px;height:60px;background:#E5F4F6;color:#2A8B97;">
            <i class="bi bi-mortarboard-fill fs-2"></i>
        </div>
        <h4 class="fw-bold mb-1">EDUVIA Admin</h4>
        <p class="text-muted small mb-0">Masuk ke panel pengelolaan Eduvia</p>
    </div>

    @if(session('success'))
        <div class="alert alert-success small">{{ session('success') }}</div>
    @endif
    @if($errors->any())
        <div class="alert alert-danger small">{{ $errors->first() }}</div>
    @endif

    <form method="POST" action="{{ route('admin.login.submit') }}">
        @csrf
        <div class="mb-3">
            <label class="form-label fw-semibold small">Email Admin</label>
            <input type="email" name="email" value="{{ old('email') }}" class="form-control" placeholder="admin@eduvia.test" required autofocus>
        </div>
        <div class="mb-3">
            <label class="form-label fw-semibold small">Kata Sandi</label>
            <input type="password" name="password" class="form-control" placeholder="••••••••" required>
        </div>
        <div class="form-check mb-3">
            <input type="checkbox" name="remember" class="form-check-input" id="remember">
            <label class="form-check-label small" for="remember">Ingat saya</label>
        </div>
        <button type="submit" class="btn btn-tosca w-100 fw-semibold py-2">Masuk</button>
    </form>
</div>
</body>
</html>
