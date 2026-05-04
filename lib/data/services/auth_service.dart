import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:local_auth/local_auth.dart';

import '../../core/constants/api_config.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
  });

  final int id;
  final String name;
  final String email;
  final String avatarUrl;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['fullName'] as String? ?? json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
    );
  }
}

class AuthResult {
  const AuthResult({required this.token, required this.user});

  final String token;
  final AuthUser user;
}

class AuthService {
  AuthService({
    FlutterSecureStorage? storage,
    LocalAuthentication? localAuth,
    http.Client? client,
  })  : _storage = storage ?? const FlutterSecureStorage(),
        _localAuth = localAuth ?? LocalAuthentication(),
        _client = client ?? http.Client();

  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuth;
  final http.Client _client;

  static const String _tokenKey = 'session_token';
  static const String _emailKey = 'session_email';
  static const String _nameKey = 'session_name';
  static const String _avatarKey = 'session_avatar';

  Future<AuthResult> loginWithEmailPassword(String email, String password) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      throw Exception('Email and password are required.');
    }
    if (!email.contains('@')) {
      throw Exception('Please provide a valid email address.');
    }

    return _authenticate(
      path: '/api/auth/login',
      payload: {
        'email': email.trim(),
        'password': password,
      },
    );
  }

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _authenticate(
      path: '/api/auth/signup',
      payload: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      },
    );
  }

  Future<bool> hasActiveSession() async {
    final token = await _storage.read(key: _tokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<String?> readToken() {
    return _storage.read(key: _tokenKey);
  }

  Future<String?> readEmail() {
    return _storage.read(key: _emailKey);
  }

  Future<AuthUser?> readStoredUser() async {
    final name = await _storage.read(key: _nameKey);
    final email = await _storage.read(key: _emailKey);
    final avatarUrl = await _storage.read(key: _avatarKey);

    if (name == null || email == null || avatarUrl == null) {
      return null;
    }

    return AuthUser(id: 0, name: name, email: email, avatarUrl: avatarUrl);
  }

  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _nameKey);
    await _storage.delete(key: _avatarKey);
  }

  Future<bool> canUseBiometrics() async {
    if (kIsWeb) {
      return false;
    }
    try {
      final canCheck = await _localAuth.canCheckBiometrics.timeout(
        const Duration(seconds: 3),
        onTimeout: () => false,
      );
      final supported = await _localAuth.isDeviceSupported().timeout(
        const Duration(seconds: 3),
        onTimeout: () => false,
      );
      return canCheck || supported;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    if (kIsWeb) {
      return false;
    }
    final hasSession = await hasActiveSession();
    if (!hasSession) {
      return false;
    }
    try {
      return _localAuth.authenticate(
        localizedReason: 'Authenticate to open SmartCampus',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<AuthResult> _authenticate({
    required String path,
    required Map<String, dynamic> payload,
  }) async {
    final response = await _client
        .post(
          Uri.parse('${ApiConfig.baseUrl}$path'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 10));

    final decoded = _decode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        decoded['message'] as String? ?? 'Authentication request failed.',
      );
    }

    final userJson = Map<String, dynamic>.from(decoded['user'] as Map);
    final token = decoded['token'] as String? ?? '';
    final user = AuthUser.fromJson(userJson);

    await _persistSession(token: token, user: user);

    return AuthResult(token: token, user: user);
  }

  Future<void> _persistSession({
    required String token,
    required AuthUser user,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _emailKey, value: user.email);
    await _storage.write(key: _nameKey, value: user.name);
    await _storage.write(key: _avatarKey, value: user.avatarUrl);
  }

  Map<String, dynamic> _decode(String body) {
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    return decoded;
  }
}
