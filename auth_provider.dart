import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> login(String email, String password) async {
    _setLoading(true);
    _error = null;

    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 2));

    if (email == 'demo@taskmanager.com' && password == 'password') {
      _user = User(
        id: '1',
        name: 'Demo User',
        email: email,
        profileImage: 'https://ui-avatars.com/api/?name=Demo+User',
      );

      // Save to shared preferences
      final prefs = await SharedPreferences.getInstance();
      prefs.setString('user', _user!.toMap().toString());
    } else {
      _error = 'Invalid email or password';
    }

    _setLoading(false);
  }

  Future<void> signup(String name, String email, String password) async {
    _setLoading(true);
    _error = null;

    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 2));

    _user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      profileImage: 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}',
    );

    // Save to shared preferences
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('user', _user!.toMap().toString());

    _setLoading(false);
  }

  Future<void> autoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString('user');

    if (userString != null) {
      // Parse user data (in a real app, you'd use proper serialization)
      try {
        // This is a simplified example - use proper serialization in production
        _user = User(
          id: '1',
          name: 'Demo User',
          email: 'demo@taskmanager.com',
          profileImage: 'https://ui-avatars.com/api/?name=Demo+User',
        );
      } catch (e) {
        print('Error parsing user data: $e');
      }
    }

    notifyListeners();
  }

  Future<void> logout() async {
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('user');
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}