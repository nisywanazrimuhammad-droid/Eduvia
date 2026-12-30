<?php

namespace App\Http\Requests\Api;

use App\Models\Schedule;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Validator;

class UpdateScheduleRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'course_id' => ['sometimes', 'required', 'integer', 'exists:courses,id'],
            'title' => ['sometimes', 'required', 'string', 'max:255'],
            'day_of_week' => [
                'sometimes',
                'required',
                'string',
                'in:Senin,Selasa,Rabu,Kamis,Jumat,Sabtu,Minggu,Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Sunday',
            ],
            'start_time' => ['sometimes', 'required', 'regex:/^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$/'],
            'end_time' => ['sometimes', 'required', 'regex:/^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$/'],
            'room' => ['sometimes', 'nullable', 'string', 'max:100'],
            'location_name' => ['sometimes', 'nullable', 'string', 'max:150'],
            'address' => ['sometimes', 'nullable', 'string'],
            'latitude' => ['sometimes', 'nullable', 'numeric', 'between:-90,90'],
            'longitude' => ['sometimes', 'nullable', 'numeric', 'between:-180,180'],
            'is_offline' => ['sometimes', 'boolean'],
            'meeting_url' => ['sometimes', 'nullable', 'url:http,https', 'max:255'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'meeting_url.url' => 'Link kelas live harus berupa URL http/https yang valid.',
        ];
    }

    public function after(): array
    {
        return [
            function (Validator $validator): void {
                $routeSchedule = $this->route('schedule');
                $schedule = $routeSchedule instanceof Schedule
                    ? $routeSchedule
                    : Schedule::query()->find($routeSchedule);

                $start = $this->input('start_time', $schedule?->start_time);
                $end = $this->input('end_time', $schedule?->end_time);

                if (is_string($start) && is_string($end) && strtotime($end) <= strtotime($start)) {
                    $validator->errors()->add('end_time', 'Jam selesai harus lebih akhir daripada jam mulai.');
                }
            },
        ];
    }
}
