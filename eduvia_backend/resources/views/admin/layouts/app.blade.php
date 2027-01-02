<!doctype html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>@yield('title', 'Admin Dashboard') — EDUVIA</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <style>
        :root {
            --eduvia-tosca: #2A8B97;
            --eduvia-tosca-dark: #1F6E78;
            --eduvia-tosca-soft: #E5F4F6;
        }
        body { background-color: #F4F8F9; font-family: system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif; }
        .sidebar {
            width: 250px;
            min-height: 100vh;
            background: linear-gradient(180deg, var(--eduvia-tosca) 0%, var(--eduvia-tosca-dark) 100%);
            color: #fff;
        }
        .sidebar .nav-link {
            color: rgba(255,255,255,.86);
            border-radius: 10px;
            padding: 10px 14px;
            margin-bottom: 4px;
            font-weight: 500;
        }
        .sidebar .nav-link:hover,
        .sidebar .nav-link.active {
            background-color: rgba(255,255,255,.18);
            color: #fff;
        }
        .btn-tosca {
            background-color: var(--eduvia-tosca);
            border-color: var(--eduvia-tosca);
            color: #fff;
        }
        .btn-tosca:hover {
            background-color: var(--eduvia-tosca-dark);
            border-color: var(--eduvia-tosca-dark);
            color: #fff;
        }
        .text-tosca { color: var(--eduvia-tosca) !important; }
        .bg-tosca-soft { background-color: var(--eduvia-tosca-soft) !important; }
        .card { border: 0; border-radius: 14px; box-shadow: 0 2px 12px rgba(16, 24, 40, .05); }
    </style>
</head>
<body>
<div class="d-flex">
    <aside class="sidebar d-none d-lg-flex flex-column p-3">
        <div class="d-flex align-items-center gap-2 px-2 py-2 mb-3 border-bottom border-white border-opacity-25">
            <i class="bi bi-mortarboard-fill fs-4"></i>
            <div>
                <div class="fw-bold fs-5 lh-1">EDUVIA</div>
                <small class="opacity-75">Admin Panel</small>
            </div>
        </div>
        <ul class="nav flex-column flex-grow-1">
            <li class="nav-item">
                <a class="nav-link {{ request()->routeIs('admin.dashboard') ? 'active' : '' }}" href="{{ route('admin.dashboard') }}">
                    <i class="bi bi-speedometer2 me-2"></i> Dashboard
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link {{ request()->routeIs('admin.users.*') ? 'active' : '' }}" href="{{ route('admin.users.index') }}">
                    <i class="bi bi-people me-2"></i> Pelajar
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link {{ request()->routeIs('admin.courses.*') || request()->routeIs('admin.lessons.*') ? 'active' : '' }}" href="{{ route('admin.courses.index') }}">
                    <i class="bi bi-journal-code me-2"></i> Kursus &amp; Materi
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link {{ request()->routeIs('admin.orders.*') ? 'active' : '' }}" href="{{ route('admin.orders.index') }}">
                    <i class="bi bi-receipt me-2"></i> Pesanan &amp; Bayar
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link {{ request()->routeIs('admin.shipments.*') ? 'active' : '' }}" href="{{ route('admin.shipments.index') }}">
                    <i class="bi bi-truck me-2"></i> Pengiriman
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link {{ request()->routeIs('admin.notifications.*') ? 'active' : '' }}" href="{{ route('admin.notifications.index') }}">
                    <i class="bi bi-bell me-2"></i> Notifikasi
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link {{ request()->routeIs('admin.withdrawals.*') ? 'active' : '' }}" href="{{ route('admin.withdrawals.index') }}">
                    <i class="bi bi-wallet2 me-2"></i> Saldo &amp; Penarikan
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link {{ request()->routeIs('admin.payment-logs.*') ? 'active' : '' }}" href="{{ route('admin.payment-logs.index') }}">
                    <i class="bi bi-journal-text me-2"></i> Log Pembayaran
                </a>
            </li>
        </ul>
        <form method="POST" action="{{ route('admin.logout') }}" class="mt-3">
            @csrf
            <button type="submit" class="btn btn-outline-light w-100 btn-sm">
                <i class="bi bi-box-arrow-right me-1"></i> Keluar
            </button>
        </form>
    </aside>

    <div class="flex-grow-1 d-flex flex-column min-vh-100">
        <nav class="navbar bg-white shadow-sm px-4 py-3">
            <div class="d-flex align-items-center justify-content-between w-100">
                <h5 class="mb-0 fw-bold text-tosca">@yield('page_title', 'Dashboard')</h5>
                <div class="d-flex align-items-center gap-3">
                    <span class="badge bg-tosca-soft text-tosca px-3 py-2">
                        <i class="bi bi-person-circle me-1"></i> {{ auth()->user()->name ?? 'Admin' }}
                    </span>
                </div>
            </div>
        </nav>

        <main class="p-4 flex-grow-1">
            @if(session('success'))
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i>{{ session('success') }}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            @endif
            @if($errors->any())
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <ul class="mb-0 ps-3">
                        @foreach($errors->all() as $err)
                            <li>{{ $err }}</li>
                        @endforeach
                    </ul>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            @endif

            @yield('content')
        </main>
    </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
