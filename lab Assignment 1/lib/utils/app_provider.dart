import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../database/database_helper.dart';

class AppProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isDarkMode = false;
  int _notificationCount = 3;

  UserModel? get currentUser => _currentUser;
  bool get isDarkMode => _isDarkMode;
  int get notificationCount => _notificationCount;

  // App start pe session check karo
  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('darkMode') ?? false;
    final userId = prefs.getInt('userId');
    if (userId != null) {
      _currentUser = await DatabaseHelper.instance.getUserById(userId);
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    final user = await DatabaseHelper.instance.loginUser(email, password);
    if (user != null) {
      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('userId', user.id!);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register(UserModel user) async {
    final exists = await DatabaseHelper.instance.emailExists(user.email);
    if (exists) return false;
    final id = await DatabaseHelper.instance.insertUser(user);
    _currentUser = user.copyWith(id: id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('userId', id);
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    notifyListeners();
  }

  Future<void> updateProfile(UserModel user) async {
    await DatabaseHelper.instance.updateUser(user);
    _currentUser = user;
    notifyListeners();
  }

  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', _isDarkMode);
    notifyListeners();
  }

  void clearNotifications() {
    _notificationCount = 0;
    notifyListeners();
  }
}
