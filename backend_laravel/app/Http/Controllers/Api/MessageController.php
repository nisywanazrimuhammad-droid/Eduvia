<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreMessageRequest;
use App\Http\Resources\MessageResource;
use App\Http\Resources\UserSummaryResource;
use App\Models\Message;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MessageController extends Controller
{
    use ApiResponses;

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Message::query()->with(['sender.role', 'receiver.role', 'course']);

        if ($request->filled('peer_id')) {
            $peerId = $request->integer('peer_id');
            User::query()->findOrFail($peerId);

            $query->where(function ($sub) use ($user, $peerId) {
                $sub->where(fn ($q) => $q->where('sender_id', $user->id)->where('receiver_id', $peerId))
                    ->orWhere(fn ($q) => $q->where('sender_id', $peerId)->where('receiver_id', $user->id));
            })->orderBy('created_at')->orderBy('id');
        } else {
            $query->where(function ($sub) use ($user) {
                $sub->where('sender_id', $user->id)
                    ->orWhere('receiver_id', $user->id);
            })->orderByDesc('created_at')->orderByDesc('id');
        }

        if ($request->filled('course_id')) {
            $query->where('course_id', $request->integer('course_id'));
        }

        $unreadCount = Message::query()
            ->where('receiver_id', $user->id)
            ->where('is_read', false)
            ->count();

        $paginator = $query->paginate($this->resolvePerPage($request, 30));

        return $this->paginatedResponse(
            $paginator,
            MessageResource::collection($paginator->getCollection()),
            'Daftar pesan berhasil diambil.',
            ['unread_count' => $unreadCount]
        );
    }

    public function conversations(Request $request): JsonResponse
    {
        $user = $request->user();

        $messages = Message::query()
            ->where(function ($query) use ($user) {
                $query->where('sender_id', $user->id)
                    ->orWhere('receiver_id', $user->id);
            })
            ->with(['sender.role', 'receiver.role', 'course'])
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->get();

        $unreadBySender = Message::query()
            ->where('receiver_id', $user->id)
            ->where('is_read', false)
            ->selectRaw('sender_id, COUNT(*) as total')
            ->groupBy('sender_id')
            ->pluck('total', 'sender_id');

        $threads = [];
        foreach ($messages as $message) {
            $peerId = $message->sender_id === $user->id
                ? $message->receiver_id
                : $message->sender_id;

            if (isset($threads[$peerId])) {
                continue;
            }

            $peerUser = $message->sender_id === $user->id
                ? $message->receiver
                : $message->sender;

            $threads[$peerId] = [
                'peer' => new UserSummaryResource($peerUser),
                'last_message' => new MessageResource($message),
                'unread_count' => (int) ($unreadBySender[$peerId] ?? 0),
            ];
        }

        return $this->successResponse(
            array_values($threads),
            'Daftar percakapan berhasil diambil.'
        );
    }

    public function store(StoreMessageRequest $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();

        $recipient = User::query()->findOrFail($validated['receiver_id']);

        $message = Message::query()->create([
            'sender_id' => $user->id,
            'receiver_id' => $recipient->id,
            'course_id' => $validated['course_id'] ?? null,
            'body' => $validated['body'],
            'is_read' => false,
        ]);

        $message->load(['sender.role', 'receiver.role', 'course']);

        $this->safeNotifyUser(
            $recipient,
            "Pesan Baru dari {$user->name}",
            mb_strimwidth($message->body, 0, 120, '...'),
            'message',
            [
                'sender_id' => $user->id,
                'message_id' => $message->id,
                'course_id' => $message->course_id,
            ]
        );

        return $this->successResponse(
            new MessageResource($message),
            'Pesan berhasil dikirim.',
            201
        );
    }

    public function markAsRead(Request $request, Message $message): JsonResponse
    {
        if ($message->receiver_id !== $request->user()->id) {
            return $this->errorResponse('Anda hanya dapat menandai dibaca pesan yang ditujukan kepada Anda.', 403);
        }

        if (! $message->is_read) {
            $message->update(['is_read' => true]);
        }

        $message->load(['sender.role', 'receiver.role', 'course']);

        return $this->successResponse(
            new MessageResource($message),
            'Pesan ditandai sudah dibaca.'
        );
    }

    public function markConversationRead(Request $request): JsonResponse
    {
        $request->validate([
            'peer_id' => ['required', 'integer', 'exists:users,id'],
        ]);

        $updated = Message::query()
            ->where('sender_id', $request->integer('peer_id'))
            ->where('receiver_id', $request->user()->id)
            ->where('is_read', false)
            ->update(['is_read' => true]);

        return $this->successResponse(
            ['updated_count' => $updated],
            'Percakapan ditandai sudah dibaca.'
        );
    }
}
