import 'package:flutter/material.dart';
import '../models/attendance_model.dart';
import '../services/api_service.dart';

class AttendanceProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _error;

  AttendanceModel? _todayAttendance;
  AttendanceStatsModel? _stats;
  List<AttendanceModel> _history = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  AttendanceModel? get todayAttendance => _todayAttendance;
  AttendanceStatsModel? get stats => _stats;
  List<AttendanceModel> get history => _history;

  Future<void> fetchData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final futures = await Future.wait([
        _apiService.getTodayAttendance(),
        _apiService.getStats(),
      ]);

      _todayAttendance = futures[0] as AttendanceModel?;
      _stats = futures[1] as AttendanceStatsModel?;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchHistory() async {
    _isLoading = true;
    notifyListeners();

    try {
      _history = await _apiService.getHistory();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> checkIn(double lat, double lng) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.checkIn(lat, lng);
      await fetchData(); // refresh stats & today status
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> checkOut(double lat, double lng) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.checkOut(lat, lng);
      await fetchData();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAttendance(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.deleteAttendance(id);
      await fetchHistory();
      await fetchData();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
