import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'seed_data.dart';

class AuthResult {
  final UserAccount? user;
  final String? error;
  const AuthResult({this.user, this.error});
}

/// Offline-first multi-user JSON persistence backed by SharedPreferences.
/// Keeps every household's data completely isolated by user ID and survives app restarts.
class LocalDatabase {
  static const String _usersKey = 'thiruvila_users_v1';
  static const String _sessionKey = 'thiruvila_session_user_id_v1';
  static const String _themeKey = 'thiruvila_dark_mode_v1';
  static const String _demoEmail = 'family@thiruvila.in';
  static const String _demoPass = 'thiruvila123';

  static String _dataKey(String userId) => 'thiruvila_data_$userId';

  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _ensureDemoAccount();
  }

  String _generateSalt() {
    final rand = Random.secure();
    final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final input = utf8.encode('$salt::$password');
    return sha256.convert(input).toString();
  }

  List<UserAccount> _readUsers() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => UserAccount.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _writeUsers(List<UserAccount> users) async {
    await _prefs.setString(_usersKey, jsonEncode(users.map((e) => e.toJson()).toList()));
  }

  Future<void> _ensureDemoAccount() async {
    final users = _readUsers();
    final exists = users.any((u) => u.email.toLowerCase() == _demoEmail);
    if (!exists) {
      final salt = _generateSalt();
      final demo = UserAccount(
        id: 'user-demo-sundaram',
        name: 'Lakshmi Sundaram',
        familyName: 'Sundaram Family',
        email: _demoEmail,
        salt: salt,
        passwordHash: _hashPassword(_demoPass, salt),
        createdAt: DateTime.now(),
      );
      users.add(demo);
      await _writeUsers(users);
      await saveHouseholdData(demo.id, buildDemoHouseholdData());
    }
  }

  UserAccount? getCurrentSessionUser() {
    final userId = _prefs.getString(_sessionKey);
    if (userId == null) return null;
    for (final u in _readUsers()) {
      if (u.id == userId) return u;
    }
    return null;
  }

  bool getDarkMode() => _prefs.getBool(_themeKey) ?? false;

  Future<void> setDarkMode(bool dark) async {
    await _prefs.setBool(_themeKey, dark);
  }

  Future<AuthResult> register({
    required String name,
    required String familyName,
    required String email,
    required String password,
    bool loadSampleData = true,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final users = _readUsers();
    if (users.any((u) => u.email.toLowerCase() == cleanEmail)) {
      return const AuthResult(error: 'An account with this email already exists.');
    }

    final salt = _generateSalt();
    final user = UserAccount(
      id: 'u-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      familyName: familyName.trim().isEmpty ? '${name.trim()} Family' : familyName.trim(),
      email: cleanEmail,
      salt: salt,
      passwordHash: _hashPassword(password, salt),
      createdAt: DateTime.now(),
    );

    users.add(user);
    await _writeUsers(users);
    await saveHouseholdData(
      user.id,
      loadSampleData ? buildDemoHouseholdData() : const HouseholdData(),
    );
    await _prefs.setString(_sessionKey, user.id);
    return AuthResult(user: user);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final users = _readUsers();
    UserAccount? found;
    for (final u in users) {
      if (u.email.toLowerCase() == cleanEmail) {
        found = u;
        break;
      }
    }
    if (found == null) {
      return const AuthResult(error: 'No account found for this email.');
    }
    final expected = _hashPassword(password, found.salt);
    if (expected != found.passwordHash) {
      return const AuthResult(error: 'Incorrect password. Please try again.');
    }
    await _prefs.setString(_sessionKey, found.id);
    return AuthResult(user: found);
  }

  Future<AuthResult> loginDemo() async {
    return login(email: _demoEmail, password: _demoPass);
  }

  Future<void> updateUserProfile(UserAccount updated) async {
    final users = _readUsers();
    final idx = users.indexWhere((u) => u.id == updated.id);
    if (idx != -1) {
      users[idx] = updated;
      await _writeUsers(users);
    }
  }

  Future<void> logout() async {
    await _prefs.remove(_sessionKey);
  }

  HouseholdData loadHouseholdData(String userId) {
    final raw = _prefs.getString(_dataKey(userId));
    if (raw == null || raw.isEmpty) return const HouseholdData();
    try {
      return HouseholdData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const HouseholdData();
    }
  }

  Future<void> saveHouseholdData(String userId, HouseholdData data) async {
    await _prefs.setString(_dataKey(userId), jsonEncode(data.toJson()));
  }
}
