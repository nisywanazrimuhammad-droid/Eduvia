<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserSummaryResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'avatar_url' => $this->avatar_url,
            'nip' => $this->nip,
            'title' => $this->title,
            'department' => $this->department,
            'university' => $this->university,
            'is_verified' => (bool) $this->is_verified,
            'role' => $this->whenLoaded('role', fn () => $this->role?->name),
        ];
    }
}
