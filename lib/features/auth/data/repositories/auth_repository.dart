import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  String? _verificationId;

  AuthRepository(this._client, this._storage);

  // Check if running on simulator
  bool get _isSimulator => false;
  
  Future<void> requestOtp(String phone) async {
    if (_isSimulator) {
      // Use backend mock OTP on simulator (code is always 123456)
      try {
        await _client.dio.post('/auth/otp/request', data: {'phone': phone});
      } catch (e) {
        throw ApiException(message: 'Failed to send OTP. Please try again.');
      }
      return;
    }

    // Real device — use Firebase
    String formattedPhone = phone;
    if (phone.startsWith('09')) {
      formattedPhone = '+95${phone.substring(1)}';
    } else if (!phone.startsWith('+')) {
      formattedPhone = '+95$phone';
    }

    bool codeSent = false;
    String? error;

    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: formattedPhone,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {},
      verificationFailed: (FirebaseAuthException e) {
        error = e.message ?? 'OTP verification failed';
      },
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        codeSent = true;
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );

    await Future.delayed(const Duration(seconds: 2));

    if (error != null) {
      throw ApiException(message: error!);
    }
    if (!codeSent && _verificationId == null) {
      throw ApiException(message: 'Failed to send OTP. Please try again.');
    }
  }

  Future<AuthResponse> verifyOtp(String phone, String code) async {
    if (_isSimulator) {
      // Use backend mock OTP on simulator
      try {
        final resp = await _client.dio.post(
          '/auth/otp/verify',
          data: {'phone': phone, 'code': code},
        );
        final auth = AuthResponse.fromJson(resp.data);
        await _storage.saveToken(auth.token);
        return auth;
      } catch (e) {
        throw ApiException(message: 'Invalid OTP code. Please try again.');
      }
    }

    // Real device — use Firebase
    try {
      if (_verificationId == null) {
        throw ApiException(message: 'Please request OTP first');
      }

      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: code,
      );

      await _firebaseAuth.signInWithCredential(credential);

      final resp = await _client.dio.post(
        '/auth/otp/verify',
        data: {'phone': phone, 'code': 'firebase_verified'},
      );

      final auth = AuthResponse.fromJson(resp.data);
      await _storage.saveToken(auth.token);
      return auth;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-verification-code') {
        throw ApiException(message: 'Invalid OTP code. Please try again.');
      }
      throw ApiException(message: e.message ?? 'Verification failed');
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    await _storage.deleteToken();
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.getToken();
    return token != null;
  }
}