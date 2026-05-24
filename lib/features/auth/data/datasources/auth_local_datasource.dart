// lib/features/auth/data/datasources/auth_local_datasource.dart

import 'dart:async';
import '../models/user_model.dart';

// ─── Exception types (translated to Failures by the repository) ───────────────

class InvalidCredentialsException implements Exception {
  const InvalidCredentialsException();
}

class EmailAlreadyExistsException implements Exception {
  const EmailAlreadyExistsException();
}

class NotAuthenticatedException implements Exception {
  const NotAuthenticatedException();
}

// ─── Contract ─────────────────────────────────────────────────────────────────

abstract class AuthLocalDataSource {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  });
  Future<void> logout();
  Future<UserModel> getCurrentUser();
}

// ─── Implementation ───────────────────────────────────────────────────────────

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  // Simulates a session store
  UserModel? _currentUser;

  // Simulates a user database
  final List<UserModel> _users = [
    UserModel(
      id: 'usr_001',
      name: 'John Doe',
      email: 'john.doe@example.com',
      createdAt: DateTime(2023, 1, 15),
    ),
    UserModel(
      id: 'usr_002',
      name: 'Jane Smith',
      email: 'jane.smith@example.com',
      createdAt: DateTime(2023, 3, 22),
    ),
    UserModel(
      id: 'usr_003',
      name: 'Alice Johnson',
      email: 'alice.johnson@example.com',
      createdAt: DateTime(2023, 6, 5),
    ),
  ];

  // Maps email → password (plain text is fine for a mock datasource)
  final Map<String, String> _credentials = {
    'john.doe@example.com': 'Password123!',
    'jane.smith@example.com': 'SecurePass456!',
    'alice.johnson@example.com': 'Qwerty789!',
  };

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final normalizedEmail = email.toLowerCase();
    final storedPassword = _credentials[normalizedEmail];

    if (storedPassword == null || storedPassword != password) {
      throw const InvalidCredentialsException();
    }

    final user = _users.firstWhere(
      (u) => u.email.toLowerCase() == normalizedEmail,
    );

    _currentUser = user;
    return user;
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 700));

    final normalizedEmail = email.toLowerCase();
    if (_credentials.containsKey(normalizedEmail)) {
      throw const EmailAlreadyExistsException();
    }

    final newUser = UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: normalizedEmail,
      createdAt: DateTime.now(),
    );

    _users.add(newUser);
    _credentials[normalizedEmail] = password;
    _currentUser = newUser;

    return newUser;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _currentUser = null;
  }

  @override
  Future<UserModel> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (_currentUser == null) throw const NotAuthenticatedException();
    return _currentUser!;
  }
}
