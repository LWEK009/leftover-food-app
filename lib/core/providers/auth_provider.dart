import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/user_roles.dart';
import '../../features/auth/domain/user_entity.dart';

class AuthProvider extends ChangeNotifier {
  UserEntity? _currentUser;
  bool _isLoading = true;

  UserEntity? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  // Simple mock database of registered users stored in SharedPreferences
  static const String _usersKey = 'khalili_registered_users';
  static const String _sessionKey = 'khalili_user_session';

  AuthProvider() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionData = prefs.getString(_sessionKey);
    if (sessionData != null) {
      try {
        _currentUser = UserEntity.fromJson(jsonDecode(sessionData));
      } catch (e) {
        debugPrint('Error decoding session: $e');
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  // B2C / Normal User Sign Up
  Future<bool> signUpNormalUser({
    required String name,
    required String phone,
    required String email,
    required String password,
    List<String> dietaryPreferences = const [],
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1200)); // Simulate network

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey) ?? '[]';
    final List<dynamic> usersList = jsonDecode(usersJson);

    // Check if phone already registered
    if (usersList.any((u) => u['phone'] == phone)) {
      _isLoading = false;
      notifyListeners();
      return false; // Phone already registered
    }

    final newUser = UserEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      phone: phone,
      role: UserRole.receiver, // Normal user is always a receiver
      email: email,
      dietaryPreferences: dietaryPreferences,
    );

    // Save to users database
    final userData = newUser.toJson();
    userData['password'] = password; // store password in mock DB
    usersList.add(userData);
    await prefs.setString(_usersKey, jsonEncode(usersList));

    // Save session
    _currentUser = newUser;
    await prefs.setString(_sessionKey, jsonEncode(newUser.toJson()));

    _isLoading = false;
    notifyListeners();
    return true;
  }

  // B2B User Sign Up
  Future<bool> signUpB2BUser({
    required String name,
    required String phone,
    required String registerOfCommerce,
    required String businessName,
    required UserRole businessType,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1200)); // Simulate network

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey) ?? '[]';
    final List<dynamic> usersList = jsonDecode(usersJson);

    // Check if phone already registered
    if (usersList.any((u) => u['phone'] == phone)) {
      _isLoading = false;
      notifyListeners();
      return false; // Phone already registered
    }

    final newUser = UserEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      phone: phone,
      role: businessType, // bakery, restaurant, family, ngo
      registerOfCommerce: registerOfCommerce,
      businessName: businessName,
    );

    // Save to users database
    final userData = newUser.toJson();
    userData['password'] = password; // store password in mock DB
    usersList.add(userData);
    await prefs.setString(_usersKey, jsonEncode(usersList));

    // Save session
    _currentUser = newUser;
    await prefs.setString(_sessionKey, jsonEncode(newUser.toJson()));

    _isLoading = false;
    notifyListeners();
    return true;
  }

  // User Login (Normal or B2B)
  Future<bool> login({
    required String phone,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1000)); // Simulate network

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey) ?? '[]';
    final List<dynamic> usersList = jsonDecode(usersJson);

    // Add a default mock B2C user and B2B user if database is empty
    if (usersList.isEmpty) {
      final defaultUsers = [
        {
          'id': 'u1',
          'name': 'Ahmed Ali',
          'phone': '0555112233',
          'role': UserRole.receiver.index,
          'email': 'ahmed@khalili.dz',
          'password': 'password123'
        },
        {
          'id': 'b1',
          'name': 'Mohamed Khalili',
          'phone': '0666445566',
          'role': UserRole.bakery.index,
          'registerOfCommerce': 'RC-1234567-B26',
          'businessName': 'مخبزة البركة',
          'password': 'password123'
        }
      ];
      await prefs.setString(_usersKey, jsonEncode(defaultUsers));
      usersList.addAll(defaultUsers);
    }

    final userMap = usersList.firstWhere(
      (u) => u['phone'] == phone && u['password'] == password,
      orElse: () => null,
    );

    if (userMap != null) {
      _currentUser = UserEntity.fromJson(userMap);
      await prefs.setString(_sessionKey, jsonEncode(_currentUser!.toJson()));
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Logout
  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    notifyListeners();
  }

  // Update Profile (including Dietary Preferences)
  Future<void> updateProfile({
    String? name,
    String? phone,
    String? email,
    String? businessName,
    String? registerOfCommerce,
    List<String>? dietaryPreferences,
  }) async {
    if (_currentUser == null) return;

    _currentUser = UserEntity(
      id: _currentUser!.id,
      name: name ?? _currentUser!.name,
      phone: phone ?? _currentUser!.phone,
      role: _currentUser!.role,
      email: email ?? _currentUser!.email,
      businessName: businessName ?? _currentUser!.businessName,
      registerOfCommerce: registerOfCommerce ?? _currentUser!.registerOfCommerce,
      address: _currentUser!.address,
      wilaya: _currentUser!.wilaya,
      isAnonymous: _currentUser!.isAnonymous,
      dietaryPreferences: dietaryPreferences ?? _currentUser!.dietaryPreferences,
      rescuedMealsCount: _currentUser!.rescuedMealsCount,
    );

    await _syncUserToStorage();
    notifyListeners();
  }

  // Increment Rescued Meals (for Gamification Badges)
  Future<void> incrementRescuedMeals(int amount) async {
    if (_currentUser == null) return;

    _currentUser = UserEntity(
      id: _currentUser!.id,
      name: _currentUser!.name,
      phone: _currentUser!.phone,
      role: _currentUser!.role,
      email: _currentUser!.email,
      businessName: _currentUser!.businessName,
      registerOfCommerce: _currentUser!.registerOfCommerce,
      address: _currentUser!.address,
      wilaya: _currentUser!.wilaya,
      isAnonymous: _currentUser!.isAnonymous,
      dietaryPreferences: _currentUser!.dietaryPreferences,
      rescuedMealsCount: _currentUser!.rescuedMealsCount + amount,
    );

    await _syncUserToStorage();
    notifyListeners();
  }

  Future<void> _syncUserToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Update session
    await prefs.setString(_sessionKey, jsonEncode(_currentUser!.toJson()));

    // Update in mock DB
    final usersJson = prefs.getString(_usersKey) ?? '[]';
    final List<dynamic> usersList = jsonDecode(usersJson);
    
    final index = usersList.indexWhere((u) => u['id'] == _currentUser!.id);
    if (index != -1) {
      final password = usersList[index]['password']; // keep password
      final updatedData = _currentUser!.toJson();
      updatedData['password'] = password;
      usersList[index] = updatedData;
      await prefs.setString(_usersKey, jsonEncode(usersList));
    }
  }
}
