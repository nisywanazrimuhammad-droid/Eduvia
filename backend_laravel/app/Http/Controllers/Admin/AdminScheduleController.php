<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Course;
use App\Models\Schedule;
use App\Services\JitsiMeetService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Validator;
use Illuminate\View\View;

class AdminScheduleController extends Controller
{
    public function __construct(
        protected JitsiMeetService $jitsiMeetService
    ) {
    }

    /**
     * List teaching schedules across all courses with day and mode filters.
     */
    public function index(Request $request): View
    {
        $search = trim((string) $request->query('search', ''));
        $dayFilter = (string) $request->query('day_of_week', 'all');
        $modeFilter = (string) $request->query('mode', 'all');

        $query = Schedule::query()->with(['course', 'instructor']);

        if ($search !== '') {
            $query->where(function ($sub) use ($search) {
                $sub->where('title', 'like', "%{$search}%")
                    ->orWhere('room', 'like', "%{$search}%")
                    ->orWhere('location_name', 'like', "%{$search}%")
                    ->orWhere('meeting_url', 'like', "%{$search}%")
                    ->orWhereHas('course', fn ($cq) => $cq->where('title', 'like', "%{$search}%"))
                    ->orWhereHas('instructor', fn ($iq) => $iq->where('name', 'like', "%{$search}%"));
            });
        }

        if ($dayFilter !== '' && $dayFilter !== 'all') {
            $query->where('day_of_week', $dayFilter);
        }

        if ($modeFilter === 'offline') {
            $query->where('is_offline', true);
        } elseif ($modeFilter === 'online') {
            $query->where('is_offline', false);
        }

        $schedules = $query
            ->orderBy('day_of_week')
            ->orderBy('start_time')
            ->paginate(15)
            ->withQueryString();

        $days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
        $courses = Course::query()->with('instructor')->orderBy('title')->get();

        return view('admin.schedules.index', compact(
            'schedules',
            'days',
            'courses',
            'search',
            'dayFilter',
            'modeFilter',
        ));
    }

    /**
     * Store a new teaching schedule and auto-generate a Jitsi Meet room link when omitted.
     */
    public function store(Request $request): RedirectResponse
    {
        $validator = \Illuminate\Support\Facades\Validator::make($request->all(), [
            'course_id' => ['required', 'integer', 'exists:courses,id'],
            'title' => ['required', 'string', 'max:255'],
            'day_of_week' => ['required', 'string', 'in:Senin,Selasa,Rabu,Kamis,Jumat,Sabtu,Minggu'],
            'start_time' => ['required', 'regex:/^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$/'],
            'end_time' => ['required', 'regex:/^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$/'],
            'room' => ['nullable', 'string', 'max:100'],
            'location_name' => ['nullable', 'string', 'max:150'],
            'is_offline' => ['nullable', 'boolean'],
            'meeting_url' => ['nullable', 'url:http,https', 'max:255'],
        ], [
            'meeting_url.url' => 'Link kelas live harus berupa URL http/https yang valid.',
        ]);

        $validator->after(function (Validator $validator) use ($request): void {
            $start = $request->input('start_time');
            $end = $request->input('end_time');
            if (is_string($start) && is_string($end) && strtotime($end) <= strtotime($start)) {
                $validator->errors()->add('end_time', 'Jam selesai harus lebih akhir daripada jam mulai.');
            }
        });

        $validated = $validator->validate();
        $course = Course::query()->findOrFail($validated['course_id']);
        $meetingUrl = $this->jitsiMeetService->normalizeOrGenerate(
            $validated['meeting_url'] ?? null,
            $course->id
        );

        Schedule::query()->create([
            'course_id' => $course->id,
            'instructor_id' => $course->instructor_id,
            'title' => $validated['title'],
            'day_of_week' => $validated['day_of_week'],
            'start_time' => $validated['start_time'],
            'end_time' => $validated['end_time'],
            'room' => ! empty($validated['room']) ? $validated['room'] : $course->room,
            'location_name' => ! empty($validated['location_name']) ? $validated['location_name'] : $course->location_name,
            'latitude' => $course->latitude,
            'longitude' => $course->longitude,
            'is_offline' => $request->boolean('is_offline'),
            'meeting_url' => $meetingUrl,
        ]);

        return redirect()
            ->route('admin.schedules.index')
            ->with('success', "Jadwal \"{$validated['title']}\" berhasil ditambahkan dengan link kelas live: {$meetingUrl}");
    }

    /**
     * Delete a teaching schedule entry.
     */
    public function destroy(Schedule $schedule): RedirectResponse
    {
        $title = $schedule->title;
        $schedule->delete();

        return redirect()
            ->route('admin.schedules.index')
            ->with('success', "Jadwal \"{$title}\" berhasil dihapus.");
    }
}
