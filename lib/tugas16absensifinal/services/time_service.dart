import 'package:dio/dio.dart';

class TimeService {
  static final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
  ));

  /// Mengambil waktu saat ini dari internet (WorldTimeAPI)
  /// Jika gagal, akan fallback menggunakan waktu lokal perangkat.
  static Future<DateTime> getRealTime() async {
    try {
      // Menggunakan zona waktu WIB (Asia/Jakarta) sebagai standar server
      final response = await _dio.get('http://worldtimeapi.org/api/timezone/Asia/Jakarta');
      if (response.statusCode == 200 && response.data['datetime'] != null) {
        return DateTime.parse(response.data['datetime']);
      }
    } catch (e) {
      // Jika terjadi error (misal API down atau tidak ada koneksi), gunakan fallback
      print('Gagal mengambil waktu dari server, menggunakan waktu lokal: $e');
    }
    
    // Fallback menggunakan waktu lokal device jika gagal fetch
    return DateTime.now();
  }
}
