import 'dart:convert';

import 'local_storage.dart';

class AuthResult {
  final bool ok;
  final String message;
  const AuthResult(this.ok, this.message);
}

/// Sign up / log in / log out with shared_preferences.
/// ⚠️ Saving passwords in shared_preferences is NOT safe. Practice only:
/// real authentication (JWT + secure storage) comes later in the course.
class AuthService {
  AuthService._();

  static const _usersKey = 'users';
  static const _currentUserKey = 'current_user';

  static String? get currentUser =>
      LocalStorage.prefs.getString(_currentUserKey);

  static bool get isLoggedIn => currentUser != null;

  // Many accounts on one device: a map {username: password} saved as JSON.
  static Map<String, String> _readUsers() {
    final raw = LocalStorage.prefs.getString(_usersKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return {};
  }

  static String _normalize(String username) => username.trim().toLowerCase();

  static Future<AuthResult> signUp(String username, String password) async {
    final users = _readUsers();
    final key = _normalize(username);

    if (users.containsKey(key)) {
      return const AuthResult(false, 'Username already exists');
    }
    users[key] = password;
    await LocalStorage.prefs.setString(_usersKey, jsonEncode(users));
    return const AuthResult(true, 'Account created');
  }

  static Future<AuthResult> login(String username, String password) async {
    final users = _readUsers();
    final key = _normalize(username);

    if (users[key] != password) {
      return const AuthResult(false, 'Wrong username or password');
    }
    await LocalStorage.prefs.setString(_currentUserKey, key);
    return const AuthResult(true, 'Logged in');
  }

  static Future<void> logout() async {
    await LocalStorage.prefs.remove(_currentUserKey);
  }
}
