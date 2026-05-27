// lib/features/health_profile/provider/health_profile_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/health_profile_model.dart';
import '../../../core/network/dio_client.dart';
import '../../auth/provider/auth_provider.dart';

final healthProfileProvider =
AsyncNotifierProvider<HealthProfileNotifier, HealthProfile?>(
  HealthProfileNotifier.new,
);

class HealthProfileNotifier extends AsyncNotifier<HealthProfile?> {
  @override
  Future<HealthProfile?> build() async {
    return _fetchProfile();
  }

  int get _userId => ref.read(authProvider).userId ?? 0;

  Future<HealthProfile?> _fetchProfile() async {
    try {
      final res = await DioClient.instance.get('/api/health/$_userId');
      return HealthProfile.fromJson(res.data);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(Map<String, dynamic> data) async {
    try {
      await DioClient.instance.post('/api/health/$_userId', data: data);
      ref.invalidateSelf();
    } catch (e) {
      throw Exception('저장 실패: $e');
    }
  }
}