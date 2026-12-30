@extends('adminlte::page')

@php($isEdit = $category->exists)

@section('title', $isEdit ? 'Edit Kategori Kursus' : 'Tambah Kategori Kursus')

@section('content_header')
    <div class="row align-items-center">
        <div class="col-sm-6">
            <h3 class="mb-0 fw-semibold">{{ $isEdit ? 'Edit Kategori Kursus' : 'Tambah Kategori Kursus' }}</h3>
        </div>
        <div class="col-sm-6">
            <ol class="breadcrumb float-sm-end mb-0">
                <li class="breadcrumb-item"><a href="{{ route('admin.dashboard') }}">Dashboard</a></li>
                <li class="breadcrumb-item"><a href="{{ route('admin.categories.index') }}">Kategori</a></li>
                <li class="breadcrumb-item active" aria-current="page">{{ $isEdit ? 'Edit' : 'Tambah' }}</li>
            </ol>
        </div>
    </div>
@endsection

@section('content')
    @include('admin.partials.flash')

    <div class="row justify-content-center">
        <div class="col-lg-7">
            <div class="card border-0 shadow-sm">
                <div class="card-header">
                    <h5 class="card-title mb-0 fw-semibold">
                        {{ $isEdit ? "Perbarui Kategori: {$category->name}" : 'Formulir Kategori Baru' }}
                    </h5>
                </div>
                <div class="card-body">
                    <form
                        action="{{ $isEdit ? route('admin.categories.update', $category) : route('admin.categories.store') }}"
                        method="POST"
                    >
                        @csrf
                        @if ($isEdit)
                            @method('PUT')
                        @endif

                        <div class="mb-3">
                            <label for="name" class="form-label fw-semibold small">Nama Kategori <span class="text-danger">*</span></label>
                            <input
                                type="text"
                                name="name"
                                id="name"
                                class="form-control @error('name') is-invalid @enderror"
                                value="{{ old('name', $category->name) }}"
                                placeholder="Contoh: Pemrograman Mobile"
                                required
                            >
                            @error('name')
                                <div class="invalid-feedback">{{ $message }}</div>
                            @enderror
                        </div>

                        <div class="mb-3">
                            <label for="slug" class="form-label fw-semibold small">Slug URL (Opsional)</label>
                            <input
                                type="text"
                                name="slug"
                                id="slug"
                                class="form-control @error('slug') is-invalid @enderror"
                                value="{{ old('slug', $category->slug) }}"
                                placeholder="Kosongkan untuk generate otomatis dari nama"
                            >
                            @error('slug')
                                <div class="invalid-feedback">{{ $message }}</div>
                            @enderror
                        </div>

                        <div class="mb-4">
                            <label for="icon" class="form-label fw-semibold small">Nama Ikon Material / Referensi Flutter</label>
                            <input
                                type="text"
                                name="icon"
                                id="icon"
                                class="form-control @error('icon') is-invalid @enderror"
                                value="{{ old('icon', $category->icon ?? 'school') }}"
                                placeholder="Contoh: code, design_services, school, bar_chart"
                            >
                            <div class="form-text">Digunakan untuk mencocokkan ikon kategori di aplikasi Flutter.</div>
                            @error('icon')
                                <div class="invalid-feedback">{{ $message }}</div>
                            @enderror
                        </div>

                        <div class="d-flex justify-content-between">
                            <a href="{{ route('admin.categories.index') }}" class="btn btn-outline-secondary">
                                <i class="bi bi-arrow-left me-1"></i> Batal
                            </a>
                            <button type="submit" class="btn btn-primary">
                                <i class="bi bi-save me-1"></i> {{ $isEdit ? 'Simpan Perubahan' : 'Simpan Kategori' }}
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
@endsection
