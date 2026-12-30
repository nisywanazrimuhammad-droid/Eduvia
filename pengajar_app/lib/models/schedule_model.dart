class ScheduleModel {
  final String id;
  final int? backendId;
  final int? courseId;
  final int? instructorId;
  final String title;
  final String? courseTitle;
  final String? courseCode;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String? room;
  final String? locationName;
  final String? address;
  final bool isOffline;
  final String? meetingUrl;

  const ScheduleModel({
    required this.id,
    required this.title,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.backendId,
    this.courseId,
    this.instructorId,
    this.courseTitle,
    this.courseCode,
    this.room,
    this.locationName,
    this.address,
    this.isOffline = false,
    this.meetingUrl,
  });

  bool get hasMeetingUrl =>
      meetingUrl != null && meetingUrl!.trim().isNotEmpty;

  String get displayLocation {
    final loc = locationName?.trim();
    if (loc != null && loc.isNotEmpty) return loc;
    final rm = room?.trim();
    if (rm != null && rm.isNotEmpty) return rm;
    return isOffline ? 'Ruang Kelas' : 'Online via Jitsi Meet';
  }

  String get formattedTimeRange {
    final start = _formatTime(startTime);
    final end = _formatTime(endTime);
    if (start.isEmpty && end.isEmpty) return '';
    if (end.isEmpty) return start;
    return '$start - $end';
  }

  factory ScheduleModel.fromApiJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final int? parsedId = rawId is int ? rawId : int.tryParse('$rawId');
    final courseObj = json['course'] is Map
        ? Map<String, dynamic>.from(json['course'] as Map)
        : null;
    final rawMeetingUrl = json['meeting_url']?.toString().trim();

    return ScheduleModel(
      id: parsedId != null ? '$parsedId' : (json['title']?.toString() ?? ''),
      backendId: parsedId,
      courseId: (json['course_id'] as num?)?.toInt() ??
          (courseObj?['id'] as num?)?.toInt(),
      instructorId: (json['instructor_id'] as num?)?.toInt(),
      title: json['title']?.toString() ??
          courseObj?['title']?.toString() ??
          'Jadwal Mengajar',
      courseTitle: courseObj?['title']?.toString(),
      courseCode: courseObj?['code']?.toString(),
      dayOfWeek: json['day_of_week']?.toString() ?? '',
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      room: json['room']?.toString(),
      locationName: json['location_name']?.toString(),
      address: json['address']?.toString(),
      isOffline: json['is_offline'] == true || json['is_offline'] == 1,
      meetingUrl:
          (rawMeetingUrl != null && rawMeetingUrl.isNotEmpty) ? rawMeetingUrl : null,
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      if (backendId != null) 'id': backendId,
      if (courseId != null) 'course_id': courseId,
      if (instructorId != null) 'instructor_id': instructorId,
      'title': title,
      'day_of_week': dayOfWeek,
      'start_time': startTime,
      'end_time': endTime,
      if (room != null) 'room': room,
      if (locationName != null) 'location_name': locationName,
      if (address != null) 'address': address,
      'is_offline': isOffline,
      'meeting_url': meetingUrl,
      if (courseTitle != null || courseId != null || courseCode != null)
        'course': {
          if (courseId != null) 'id': courseId,
          if (courseCode != null) 'code': courseCode,
          if (courseTitle != null) 'title': courseTitle,
        },
    };
  }

  static String _formatTime(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final parts = trimmed.split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return trimmed;
  }
}
