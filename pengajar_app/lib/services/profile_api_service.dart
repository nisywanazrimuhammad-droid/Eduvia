import 'api_client.dart';

/// Service REST API untuk Profil Pengajar.
class ProfileApiService {
  ProfileApiService._();

  static final ProfileApiService instance = ProfileApiService._();

  Future<Map<String, dynamic>> fetchProfile() async {
    final response = await ApiClient.instance.get('/auth/profile');
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> fields) async {
    final response = await ApiClient.instance.put('/auth/profile', body: fields);
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }
}
