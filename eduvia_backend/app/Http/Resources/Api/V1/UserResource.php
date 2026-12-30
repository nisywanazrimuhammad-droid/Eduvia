<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $profileComplete = ! empty($this->nim) && ! empty($this->fakultas) && ! empty($this->jurusan);

        return [
            'id' => $this->id,
            'firebase_uid' => $this->firebase_uid,
            'auth_provider' => $this->auth_provider,
            'name' => $this->name,
            'nim' => $this->nim,
            'fakultas' => $this->fakultas,
            'jurusan' => $this->jurusan,
            'email' => $this->email,
            'role' => $this->role,
            'notification_enabled' => $this->notification_enabled,
            'is_active' => $this->is_active,
            'profile_complete' => $profileComplete,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
