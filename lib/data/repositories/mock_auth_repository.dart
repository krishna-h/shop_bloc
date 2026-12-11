import 'package:shop_bloc/data/models/user.dart';

import 'package:shop_bloc/data/repositories/auth_repository.dart';

/// In-memory auth backend for development.
/// Demo OTP is always [demoOtp]; demo PIN is always [demoPin].
class MockAuthRepository implements AuthRepository {
  static const demoOtp = '1234';
  static const demoPin = '1234';

  final Map<String, ({String name, String password})> _users = {
    'demo@shop.com': (name: 'Demo User', password: 'password'),
  };

  @override
  Future<User> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final record = _users[email.trim().toLowerCase()];
    if (record == null || record.password != password) {
      throw Exception('Invalid email or password');
    }
    return User(name: record.name, email: email.trim().toLowerCase());
  }

  @override
  Future<User> signup(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final key = email.trim().toLowerCase();
    if (_users.containsKey(key)) {
      throw Exception('An account with this email already exists');
    }
    _users[key] = (name: name.trim(), password: password);
    return User(name: name.trim(), email: key);
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<void> sendOtp(String email) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (_users.containsKey(email.trim().toLowerCase())) {
      throw Exception('An account with this email already exists');
    }
  }

  @override
  Future<bool> verifyOtp(String email, String code) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return code == demoOtp;
  }

  @override
  Future<bool> verifyPin(String pin) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return pin == demoPin;
  }
}
