<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Resources\TransactionResource;
use App\Models\Transaction;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class TransactionController extends Controller
{
    use ApiResponses;

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Transaction::query()->with(['course', 'bankAccount', 'payment']);

        if ($user->hasRole('admin') && $request->filled('user_id')) {
            $query->where('user_id', $request->integer('user_id'));
        } elseif (! $user->hasRole('admin')) {
            $query->where('user_id', $user->id);
        }

        if ($request->filled('type') && $request->query('type') !== 'all') {
            $query->where('type', (string) $request->query('type'));
        }

        if ($request->filled('status') && $request->query('status') !== 'all') {
            $query->where('status', (string) $request->query('status'));
        }

        if ($request->filled('course_id')) {
            $query->where('course_id', $request->integer('course_id'));
        }

        if ($request->filled('search')) {
            $search = trim((string) $request->query('search'));
            $query->where(function ($sub) use ($search) {
                $sub->where('order_code', 'like', "%{$search}%")
                    ->orWhere('description', 'like', "%{$search}%");
            });
        }

        $paginator = $query->orderByDesc('created_at')->orderByDesc('id')->paginate(
            $this->resolvePerPage($request, 20)
        );

        return $this->paginatedResponse(
            $paginator,
            TransactionResource::collection($paginator->getCollection()),
            'Daftar transaksi berhasil diambil.'
        );
    }

    public function show(Request $request, Transaction $transaction): JsonResponse
    {
        if (! $this->isOwnerOrAdmin($request->user(), $transaction->user_id)) {
            return $this->errorResponse('Anda tidak memiliki akses ke detail transaksi ini.', 403);
        }

        $transaction->load(['course', 'bankAccount', 'payment.logs']);

        return $this->successResponse(
            new TransactionResource($transaction),
            'Detail transaksi berhasil diambil.'
        );
    }
}
