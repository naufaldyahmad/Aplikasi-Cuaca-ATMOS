/// Base failure class representing domain and data layer errors
abstract class Failure {
  final String message;
  final int? statusCode;

  const Failure(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Terjadi kesalahan pada server cuaca.', int? statusCode])
      : super(statusCode: statusCode);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Koneksi internet bermasalah. Periksa jaringan Anda.']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'Permintaan waktu habis. Silakan coba beberapa saat lagi.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Data cache lokal tidak tersedia.']);
}

class LocationFailure extends Failure {
  const LocationFailure([super.message = 'Tidak dapat mengakses lokasi perangkat.']);
}

class ParsingFailure extends Failure {
  const ParsingFailure([super.message = 'Gagal memproses data cuaca.']);
}
