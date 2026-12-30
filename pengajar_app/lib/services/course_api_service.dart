import '../models/schedule_model.dart';
import 'api_client.dart';

/// Service REST API untuk Dashboard, Kategori, Kursus, Modul, dan Jadwal Mengajar.
class CourseApiService {
  CourseApiService._();

  static final CourseApiService instance = CourseApiService._();

  Future<Map<String, dynamic>> fetchDashboard() async {
    final response = await ApiClient.instance.get('/dashboard');
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> fetchCategories() async {
    final response = await ApiClient.instance.get('/categories');
    return _extractList(response['data']);
  }

  Future<List<Map<String, dynamic>>> fetchCourses({
    String? status,
    int? categoryId,
    String? search,
    String? scope,
    int perPage = 50,
  }) async {
    final query = <String, String>{'per_page': '$perPage'};
    if (status != null && status.isNotEmpty && status != 'all') {
      query['status'] = status;
    }
    if (categoryId != null) {
      query['category_id'] = '$categoryId';
    }
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (scope != null && scope.isNotEmpty) {
      query['scope'] = scope;
    }

    final response = await ApiClient.instance.get('/courses', queryParams: query);
    return _extractList(response['data']);
  }

  Future<Map<String, dynamic>> fetchCourseDetail(int courseId) async {
    final response = await ApiClient.instance.get('/courses/$courseId');
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> createCourse(Map<String, dynamic> payload) async {
    final response = await ApiClient.instance.post('/courses', body: payload);
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> updateCourse(
    int courseId,
    Map<String, dynamic> payload,
  ) async {
    final response = await ApiClient.instance.put(
      '/courses/$courseId',
      body: payload,
    );
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<void> deleteCourse(int courseId) async {
    await ApiClient.instance.delete('/courses/$courseId');
  }

  Future<List<Map<String, dynamic>>> fetchModules(int courseId) async {
    final response = await ApiClient.instance.get('/courses/$courseId/modules');
    return _extractList(response['data']);
  }

  Future<Map<String, dynamic>> addModule(
    int courseId,
    Map<String, dynamic> payload,
  ) async {
    final response = await ApiClient.instance.post(
      '/courses/$courseId/modules',
      body: payload,
    );
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> updateModule(
    int courseId,
    int moduleId,
    Map<String, dynamic> payload,
  ) async {
    final response = await ApiClient.instance.put(
      '/courses/$courseId/modules/$moduleId',
      body: payload,
    );
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<void> deleteModule(int courseId, int moduleId) async {
    await ApiClient.instance.delete('/courses/$courseId/modules/$moduleId');
  }

  Future<List<Map<String, dynamic>>> fetchSchedules({
    String? dayOfWeek,
    int? courseId,
    bool? isOffline,
    int perPage = 50,
  }) async {
    final query = <String, String>{'per_page': '$perPage'};
    if (dayOfWeek != null && dayOfWeek.isNotEmpty && dayOfWeek != 'all') {
      query['day_of_week'] = dayOfWeek;
    }
    if (courseId != null) {
      query['course_id'] = '$courseId';
    }
    if (isOffline != null) {
      query['is_offline'] = isOffline ? '1' : '0';
    }

    final response = await ApiClient.instance.get(
      '/schedules',
      queryParams: query,
    );
    return _extractList(response['data']);
  }

  Future<Map<String, dynamic>> createSchedule(
    Map<String, dynamic> payload,
  ) async {
    final response = await ApiClient.instance.post('/schedules', body: payload);
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> updateSchedule(
    int scheduleId,
    Map<String, dynamic> payload,
  ) async {
    final response = await ApiClient.instance.put(
      '/schedules/$scheduleId',
      body: payload,
    );
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<void> deleteSchedule(int scheduleId) async {
    await ApiClient.instance.delete('/schedules/$scheduleId');
  }

  Future<Map<String, dynamic>> fetchScheduleDetail(int scheduleId) async {
    final response = await ApiClient.instance.get('/schedules/$scheduleId');
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<List<ScheduleModel>> fetchScheduleModels({
    String? dayOfWeek,
    int? courseId,
    bool? isOffline,
    int perPage = 50,
  }) async {
    final items = await fetchSchedules(
      dayOfWeek: dayOfWeek,
      courseId: courseId,
      isOffline: isOffline,
      perPage: perPage,
    );
    return items.map(ScheduleModel.fromApiJson).toList();
  }

  Future<ScheduleModel> createScheduleModel(
    Map<String, dynamic> payload,
  ) async {
    final created = await createSchedule(payload);
    return ScheduleModel.fromApiJson(created);
  }

  Future<ScheduleModel> updateScheduleModel(
    int scheduleId,
    Map<String, dynamic> payload,
  ) async {
    final updated = await updateSchedule(scheduleId, payload);
    return ScheduleModel.fromApiJson(updated);
  }

  Future<Map<String, dynamic>> inspectYouTubeUrl(String url) async {
    final response = await ApiClient.instance.post(
      '/youtube/inspect',
      body: {'url': url.trim()},
    );
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  List<Map<String, dynamic>> _extractList(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return const <Map<String, dynamic>>[];
  }
}
