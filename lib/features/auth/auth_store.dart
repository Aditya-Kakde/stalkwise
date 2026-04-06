import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    this.token,
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final String? token;

  AuthUser copyWith({
    String? id,
    String? name,
    String? email,
    String? password,
    String? token,
  }) {
    return AuthUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      token: token ?? this.token,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'token': token,
    };
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      token: json['token'] as String?,
    );
  }
}

class AuthStore extends ChangeNotifier {
  AuthStore._();

  static final AuthStore instance = AuthStore._();

  static const _registeredUserKey = 'auth.registered_user';
  static const _isLoggedInKey = 'auth.is_logged_in';
  static const _sessionUserIdKey = 'auth.session.user_id';
  static const _sessionEmailKey = 'auth.session.email';
  static const _sessionTokenKey = 'auth.session.token';
  static const _hasSeenOnboardingKey = 'auth.has_seen_onboarding';

  AuthUser? _registeredUser;
  bool _authenticated = false;
  bool _initialized = false;
  bool _hasSeenOnboarding = false;

  AuthUser? get registeredUser => _registeredUser;
  bool get isAuthenticated => _authenticated;
  bool get isInitialized => _initialized;
  bool get hasRegisteredUser => _registeredUser != null;
  bool get hasSeenOnboarding => _hasSeenOnboarding;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedUser = prefs.getString(_registeredUserKey);
    if (savedUser != null && savedUser.isNotEmpty) {
      final decoded = jsonDecode(savedUser) as Map<String, dynamic>;
      _registeredUser = AuthUser.fromJson(decoded);
    }
    _hasSeenOnboarding = prefs.getBool(_hasSeenOnboardingKey) ?? false;

    final sessionUserId = prefs.getString(_sessionUserIdKey);
    final sessionEmail = prefs.getString(_sessionEmailKey);
    final sessionToken = prefs.getString(_sessionTokenKey);
    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    final user = _registeredUser;
    _authenticated = isLoggedIn &&
        user != null &&
        sessionUserId == user.id &&
        sessionEmail == user.email &&
        (sessionToken == null || sessionToken == user.token);
    _initialized = true;
    notifyListeners();
  }

  Future<void> markOnboardingSeen() async {
    _hasSeenOnboarding = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hasSeenOnboardingKey, true);
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    _registeredUser = AuthUser(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      password: password,
      token: 'session-${DateTime.now().microsecondsSinceEpoch}',
    );
    _authenticated = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _registeredUserKey,
      jsonEncode(_registeredUser!.toJson()),
    );
    await _persistSession(
      prefs,
      user: _registeredUser!,
    );
    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final user = _registeredUser;
    if (user == null) {
      _authenticated = false;
      notifyListeners();
      return false;
    }

    final matches = user.email == email.trim().toLowerCase() &&
        user.password == password;
    if (!matches) {
      _authenticated = false;
      notifyListeners();
      return false;
    }

    final sessionToken = user.token ?? 'session-${DateTime.now().microsecondsSinceEpoch}';
    _registeredUser = user.copyWith(token: sessionToken);
    _authenticated = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _registeredUserKey,
      jsonEncode(_registeredUser!.toJson()),
    );
    await _persistSession(
      prefs,
      user: _registeredUser!,
    );
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _authenticated = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
    await prefs.remove(_sessionUserIdKey);
    await prefs.remove(_sessionEmailKey);
    await prefs.remove(_sessionTokenKey);
    notifyListeners();
  }

  Future<void> _persistSession(
    SharedPreferences prefs, {
    required AuthUser user,
  }) async {
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_sessionUserIdKey, user.id);
    await prefs.setString(_sessionEmailKey, user.email);
    if (user.token != null) {
      await prefs.setString(_sessionTokenKey, user.token!);
    } else {
      await prefs.remove(_sessionTokenKey);
    }
  }
}

bool isValidEmail(String value) {
  final email = value.trim();
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
}
