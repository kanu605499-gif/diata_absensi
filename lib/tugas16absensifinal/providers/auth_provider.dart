import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';
import '../models/training_model.dart';
import '../models/batch_model.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _error;
  UserModel? _user;

  List<TrainingModel> _trainings = [];
  List<BatchModel> _batches = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  UserModel? get user => _user;
  List<TrainingModel> get trainings => _trainings;
  List<BatchModel> get batches => _batches;

  Future<void> init() async {
    await fetchTrainingsAndBatches();
  }

  Future<bool> loginWithStoredToken() async {
    final hasToken = await _apiService.hasToken();
    if (hasToken) {
      // Opt: Verify if token is still valid by trying to fetch profile
      try {
        await fetchProfile();
        return true;
      } catch (e) {
        await logout();
        return false;
      }
    }
    return false;
  }

  Future<void> fetchTrainingsAndBatches() async {
    try {
      _trainings = await _apiService.getTrainings();
      _batches = await _apiService.getBatches();
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching trainings/batches: $e");
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.login(email, password);
      await fetchProfile();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String jenisKelamin,
    required String batchId,
    required String trainingId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.register(
        name: name,
        email: email,
        password: password,
        jenisKelamin: jenisKelamin,
        batchId: batchId,
        trainingId: trainingId,
      );
      await fetchProfile();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchProfile() async {
    try {
      _user = await _apiService.getProfile();
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching profile: $e");
    }
  }

  Future<bool> updateProfile(String name, String email, {String? profilePhotoBase64, String? trainingId, String? batchId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _apiService.updateProfile(name, email, profilePhotoBase64: profilePhotoBase64, trainingId: trainingId, batchId: batchId);
      if (_user?.profilePhoto != null) {
        await NetworkImage(_user!.profilePhoto!).evict();
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _apiService.logout();
    _user = null;
    notifyListeners();
  }
}
