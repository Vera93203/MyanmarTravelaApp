class AppConstants {
  AppConstants._();

  static const String baseUrl = 'http://192.168.1.91:3000/api';
  static const String jwtKey = 'jwt_token';
  static const String langKey = 'app_language';

  static const String en = 'en';
  static const String my = 'my';

  static const int pageSize = 15;
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
}