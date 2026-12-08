import 'package:dio/dio.dart';
import '../constants/api_constants.dart';

/// Centralized Dio HTTP Client with configured timeouts and headers
class DioClient {
  final Dio dio;

  DioClient({Dio? customDio})
      : dio = customDio ??
            Dio(
              BaseOptions(
                connectTimeout: ApiConstants.connectTimeout,
                receiveTimeout: ApiConstants.receiveTimeout,
                headers: {
                  'Accept': 'application/json',
                  'User-Agent': 'ATMOS-Weather-App/1.0',
                },
              ),
            );
}
