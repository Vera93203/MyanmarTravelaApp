import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/storage_service.dart';
import '../models/auth_models.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioClientProvider);
  final storage = ref.watch(storageServiceProvider);
  return AuthRepository(dio, storage);
});

class AuthRepository {
  final DioClient _client;
  final StorageService _storage;

  AuthRepository(this._client, this._storage);

  Future<void> requestOtp(String phone) async {
    try {
      await _client.dio.post('/auth/otp/request', data: {'phone': phone});
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<AuthResponse> verifyOtp(String phone, String code) async {
    try {
      final resp = await _client.dio.post(
        '/auth/otp/verify',
        data: {'phone': phone, 'code': code},
      );
      final auth = AuthResponse.fromJson(resp.data);
      await _storage.saveToken(auth.token);
      return auth;
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> logout() async {
    await _storage.deleteToken();
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.getToken();
    return token != null;
  }
}