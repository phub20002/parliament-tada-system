import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  String? _role;
  Map<String, dynamic>? _userData;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  String? get role => _role;
  Map<String, dynamic>? get userData => _userData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  bool get isRA => _role == 'ra';
  bool get isAdmin => _role == 'admin';

  String? get raId => _userData?['raId'];
  String? get mpId => _userData?['mpId'];
  String? get fullName => _userData?['fullName'];
  String? get assignedMpName => _userData?['assignedMpName'];
  String? get constituency => _userData?['constituency'];
  String? get employeeId => _userData?['employeeId'];

  AuthProvider() {
    _init();
  }

  void _init() {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      _user = user;
      if (user != null) {
        _userData = await _authService.getUserData(user.uid);
        _role = _userData?['role'];
      } else {
        _userData = null;
        _role = null;
      }
      notifyListeners();
    });
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.login(email, password);

    if (result['success']) {
      _userData = await _authService.getUserData(result['uid']);
      _role = result['role'] ?? _userData?['role'];
    } else {
      _error = result['error'];
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<Map<String, dynamic>> signUp({
    required String fullName,
    required String employeeId,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.signUp(
      fullName: fullName,
      employeeId: employeeId,
      email: email,
      password: password,
    );

    if (result['success']) {
      _userData = await _authService.getUserData(result['uid']);
      _role = _userData?['role'];
    } else {
      _error = result['error'];
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _role = null;
    _userData = null;
    notifyListeners();
  }
}
