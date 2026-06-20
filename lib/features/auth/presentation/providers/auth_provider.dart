import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../../data/models/user_model.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/app_constants.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.unknown;
  UserModel? _user;
  String? _error;
  bool _loading = false;

  AuthStatus get status  => _status;
  UserModel? get user    => _user;
  String?    get error   => _error;
  bool       get loading => _loading;
  bool get isAuth        => _status == AuthStatus.authenticated;

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token  = prefs.getString(AppConstants.tokenKey);
    final userJson = prefs.getString(AppConstants.userKey);
    if (token != null && userJson != null) {
      _user   = UserModel.fromJson(jsonDecode(userJson));
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final res = await ApiClient.instance.dio.post('/auth/login',
          data: {'email': email, 'password': password});
      await _saveSession(res.data['data']);
      return true;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] ?? 'Login failed';
      _status = AuthStatus.unauthenticated;
      return false;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<bool> register(String fullName, String email, String password, String? phone) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final res = await ApiClient.instance.dio.post('/auth/register', data: {
        'fullName': fullName, 'email': email,
        'password': password, 'phone': phone,
      });
      await _saveSession(res.data['data']);
      return true;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] ?? 'Registration failed';
      return false;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);
    _user   = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> _saveSession(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final token = data['token'] as String;
    final user  = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    await prefs.setString(AppConstants.tokenKey, token);
    await prefs.setString(AppConstants.userKey, jsonEncode(user.toJson()));
    _user   = user;
    _status = AuthStatus.authenticated;
  }
}
