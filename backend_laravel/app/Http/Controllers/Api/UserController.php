<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\UpdateProfileRequest;
use App\Http\Resources\UserSummaryResource;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class UserController extends Controller
{
    use ApiResponses;

    public function index(Request $request): JsonResponse
    {
        $query = User::query()->with('role');

        if ($request->filled('role') && $request->query('role') !== 'all') {
            $roleName = (string) $request->query('role');
            $query->whereHas('role', fn ($q) => $q->where('name', $roleName));
        }

        if ($request->filled('search')) {
            $search = trim((string) $request->query('search'));
            $query->where(function ($sub) use ($search) {
                $sub->where('name', 'like', "%{$search}%")
                    ->orWhere('email', 'like', "%{$search}%")
                    ->orWhere('nip', 'like', "%{$search}%");
            });
        }

        $paginator = $query->orderBy('name')->paginate($this->resolvePerPage($request, 20));

        return $this->paginatedResponse(
            $paginator,
            UserSummaryResource::collection($paginator->getCollection()),
            'Daftar pengguna berhasil diambil.'
        );
    }

    public function show(Request $request, User $user): JsonResponse
    {
        $user->load('role');
        if ($this->isOwnerOrAdmin($request->user(), $user->id)) {
            $user->load('wallet');

            return $this->successResponse($user, 'Detail pengguna berhasil diambil.');
        }

        return $this->successResponse(
            new UserSummaryResource($user),
            'Profil ringkas pengguna berhasil diambil.'
        );
    }

    public function update(UpdateProfileRequest $request, User $user): JsonResponse
    {
        if (! $this->isOwnerOrAdmin($request->user(), $user->id)) {
            return $this->errorResponse('Anda tidak memiliki izin mengubah profil pengguna lain.', 403);
        }

        $user->update($request->validated());
        $user->load(['role', 'wallet']);

        return $this->successResponse(
            $user,
            'Data pengguna berhasil diperbarui.'
        );
    }
}
