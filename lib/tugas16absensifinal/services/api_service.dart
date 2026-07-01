import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../models/attendance_model.dart';
import '../models/training_model.dart';
import '../models/batch_model.dart';
import 'time_service.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://appabsensi.mobileprojp.com/api',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'Accept': 'application/json',
    },
  ));

  final _storage = const FlutterSecureStorage();

  ApiService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
    ));
  }

  // --- AUTH ---
  Future<String> login(String email, String password) async {
    try {
      final response = await _dio.post('/login', data: {
        'email': email,
        'password': password,
      });
      if (response.statusCode == 200 && response.data['data'] != null) {
        final token = response.data['data']['token'];
        await _storage.write(key: 'auth_token', value: token);
        return token;
      }
      throw Exception('Format token tidak valid');
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw Exception(e.response?.data['message']);
      }
      throw Exception('Gagal login. Periksa koneksi internet.');
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String jenisKelamin,
    required String batchId,
    required String trainingId,
  }) async {
    try {
      final response = await _dio.post('/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'jenis_kelamin': jenisKelamin,
        'batch_id': batchId,
        'training_id': trainingId,
      });
      if (response.statusCode == 200 && response.data['data'] != null) {
        final token = response.data['data']['token'];
        await _storage.write(key: 'auth_token', value: token);
      } else {
        throw Exception('Format respons register tidak valid');
      }
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw Exception(e.response?.data['message']);
      }
      throw Exception('Gagal register.');
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
  }

  Future<bool> hasToken() async {
    final token = await _storage.read(key: 'auth_token');
    return token != null;
  }

  // --- PROFILE ---
  Future<UserModel> getProfile() async {
    try {
      final response = await _dio.get('/profile');
      if (response.statusCode == 200) {
        debugPrint('=== PROFILE RAW RESPONSE ===');
        debugPrint(response.data['data'].toString());
        debugPrint('============================');
        return UserModel.fromJson(response.data['data']);
      }
      throw Exception('Gagal mengambil profil');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Error mengambil profil');
    }
  }

  Future<UserModel> updateProfile(String name, String email, {String? profilePhotoBase64, String? trainingId, String? batchId}) async {
    try {
      final response = await _dio.put('/profile', data: {
        'name': name,
        'email': email,
        if (trainingId != null) 'training_id': trainingId,
        if (batchId != null) 'batch_id': batchId,
      });
      if (response.statusCode != 200) {
        throw Exception('Gagal memperbarui profil');
      }

      if (profilePhotoBase64 != null) {
        final photoResponse = await _dio.put('/profile/photo', data: {
          'profile_photo': profilePhotoBase64,
        });
        if (photoResponse.statusCode != 200) {
          throw Exception('Gagal memperbarui foto profil');
        }
      }
      return UserModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Error update profil');
    }
  }

  // --- ATTENDANCE ---
  Future<AttendanceModel?> getTodayAttendance() async {
    try {
      final date = DateTime.now().toIso8601String().split('T')[0];
      final response = await _dio.get('/absen/today', queryParameters: {
        'attendance_date': date,
      });
      if (response.statusCode == 200 && response.data['data'] != null) {
        return AttendanceModel.fromJson(response.data['data']);
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw Exception(e.response?.data['message'] ?? 'Error data absensi hari ini');
    }
  }

  Future<AttendanceStatsModel> getStats() async {
    try {
      final now = DateTime.now();
      // Get stats for current month as example
      final start = DateTime(now.year, now.month, 1).toIso8601String().split('T')[0];
      final end = DateTime(now.year, now.month + 1, 0).toIso8601String().split('T')[0];
      
      final response = await _dio.get('/absen/stats', queryParameters: {
        'start': start,
        'end': end,
      });
      if (response.statusCode == 200) {
        return AttendanceStatsModel.fromJson(response.data['data']);
      }
      throw Exception('Gagal memuat statistik');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Error mengambil statitik');
    }
  }

  Future<void> checkIn(double lat, double lng) async {
    try {
      final now = await TimeService.getRealTime();
      final date = now.toIso8601String().split('T')[0];
      final time = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
      
      String status = 'masuk';
      if (now.hour >= 8 && now.hour < 11) {
        status = 'telat';
      } else if (now.hour >= 11 || now.hour < 7) {
        // Sebelum jam 7 pagi atau sesudah jam 11 siang masuk ke alpha
        status = 'alpha';
      }

      await _dio.post('/absen/check-in', data: {
        'attendance_date': date,
        'check_in': time,
        'check_in_lat': lat,
        'check_in_lng': lng,
        'check_in_address': 'Lokasi: $lat, $lng',
        'status': status,
      });
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal absen masuk');
    }
  }

  Future<void> checkOut(double lat, double lng) async {
    try {
      final now = await TimeService.getRealTime();
      final date = now.toIso8601String().split('T')[0];
      final time = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
      await _dio.post('/absen/check-out', data: {
        'attendance_date': date,
        'check_out': time,
        'check_out_lat': lat,
        'check_out_lng': lng,
        'check_out_location': '$lat, $lng',
        'check_out_address': 'Lokasi: $lat, $lng',
      });
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal absen keluar');
    }
  }

  Future<List<AttendanceModel>> getHistory() async {
    try {
      final response = await _dio.get('/absen/history');
      if (response.statusCode == 200) {
        final List data = response.data['data'] ?? [];
        return data.map((e) => AttendanceModel.fromJson(e)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal mengambil riwayat');
    }
  }

  Future<void> deleteAttendance(int id) async {
    try {
      await _dio.delete('/absen/$id');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal menghapus absensi');
    }
  }

  // --- TRAININGS & BATCHES ---
  Future<List<TrainingModel>> getTrainings() async {
    try {
      final response = await _dio.get('/trainings');
      if (response.statusCode == 200) {
        final List data = response.data['data'] ?? [];
        return data.map((e) => TrainingModel.fromJson(e)).toList();
      }
      return [];
    } on DioException {
      return [];
    }
  }

  Future<List<BatchModel>> getBatches() async {
    try {
      final response = await _dio.get('/batches');
      if (response.statusCode == 200) {
        final List data = response.data['data'] ?? [];
        return data.map((e) => BatchModel.fromJson(e)).toList();
      }
      return [];
    } on DioException {
      return [];
    }
  }
}
