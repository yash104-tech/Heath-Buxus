import 'package:dio/dio.dart';

/// Integration-readiness point for the real Health Buxus Cloud Platform
/// API (Spring Boot / API Gateway per the HLD) and, later, the Python
/// AI service. No module should construct its own [Dio] instance —
/// repositories that need HTTP should take an [ApiClient].
///
/// Nothing in this app calls a real network endpoint yet; every feature
/// is wired against mock repositories. This class exists so that
/// swapping a mock repository for a real one only means plugging it in
/// here, not touching UI or state-management code.
class ApiClient {
  ApiClient({String? baseUrl})
    : dio = Dio(
        BaseOptions(
          baseUrl:
              baseUrl ??
              const String.fromEnvironment('HB_API_BASE_URL', defaultValue: ''),
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      ) {
    // Access/refresh token attachment and central error logging are added
    // here once the Authentication module's real repository exists.
    // Never log request/response bodies for endpoints that carry health
    // data or tokens.
  }

  final Dio dio;
}
