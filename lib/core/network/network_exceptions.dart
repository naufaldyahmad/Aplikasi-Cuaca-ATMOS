import 'package:dio/dio.dart';
import '../errors/failures.dart';

/// Maps DioExceptions to user-friendly domain Failures
class NetworkExceptionMapper {
  NetworkExceptionMapper._();

  static Failure map(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure('Koneksi timeout. Server membutuhkan waktu terlalu lama untuk merespons.');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 429) {
          return const ServerFailure('Batas permintaan API tercapai (Rate Limit 429). Mohon tunggu sejenak.', 429);
        }
        if (statusCode != null && statusCode >= 500) {
          return ServerFailure('Kesalahan server cuaca ($statusCode). Coba lagi nanti.', statusCode);
        }
        return ServerFailure('Permintaan tidak valid ($statusCode).', statusCode);
      case DioExceptionType.connectionError:
        return const NetworkFailure('Tidak ada koneksi internet. Menggunakan data tersimpan jika tersedia.');
      case DioExceptionType.cancel:
        return const NetworkFailure('Permintaan dibatalkan.');
      case DioExceptionType.unknown:
      default:
        return NetworkFailure('Terjadi kesalahan jaringan: ${error.message ?? 'Unknown error'}');
    }
  }
}
