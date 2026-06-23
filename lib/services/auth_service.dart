import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyCurrentUsername = 'current_username';
  static const String _keyUsersDb = 'users_db';

  // Legacy single-account keys, kept only for one-time migration.
  static const String _legacyUsername = 'username';
  static const String _legacyPassword = 'password';
  static const String _legacyEmail = 'email';
  static const String _legacyProfilePicture = 'profile_picture_path';

  static const Map<String, String> _seedAccounts = {
    'user': 'user123',
  };

  Future<Map<String, dynamic>> _loadUsersDb(SharedPreferences prefs) async {
    final raw = prefs.getString(_keyUsersDb);
    if (raw != null) {
      return Map<String,
          dynamic>.from(json.decode(raw));
    }

    // First run after upgrading from the single-account model: bring the
    // existing local account into the new per-user database.
    final db = <String, dynamic>{};
    final legacyUser = prefs.getString(_legacyUsername);
    if (legacyUser != null) {
      db[legacyUser] = {
        'password': prefs.getString(_legacyPassword) ?? _seedAccounts[legacyUser] ?? '',
        'email': prefs.getString(_legacyEmail),
        'profilePicturePath': prefs.getString(_legacyProfilePicture),
      };
    }
    return db;
  }

  Future<void> _saveUsersDb(SharedPreferences prefs, Map<String, dynamic> db) async {
    await prefs.setString(_keyUsersDb, json.encode(db));
  }

  // Null if nobody's logged in or their account is missing from the db.
  Future<({String username, Map<String, dynamic> db, Map<String, dynamic> account})?>
      _getCurrentAccount(SharedPreferences prefs) async {
    final username = prefs.getString(_keyCurrentUsername);
    if (username == null) return null;
    final db = await _loadUsersDb(prefs);
    final account = db[username] as Map<String, dynamic>?;
    if (account == null) return null;
    return (username: username, db: db, account: account);
  }

  Future<bool> login(String username, String password) async {
    final trimmedUser = username.trim().toLowerCase();
    final trimmedPass = password.trim();

    final prefs = await SharedPreferences.getInstance();
    final db = await _loadUsersDb(prefs);
    final account = db[trimmedUser] as Map<String, dynamic>?;

    bool isValid;
    if (account != null) {
      isValid = account['password'] == trimmedPass;
    } else {
      isValid = _seedAccounts.containsKey(trimmedUser) &&
          _seedAccounts[trimmedUser] == trimmedPass;
      if (isValid) {
        db[trimmedUser] = {
          'password': trimmedPass,
          'email': null,
          'profilePicturePath': null,
        };
        await _saveUsersDb(prefs, db);
      }
    }

    if (isValid) {
      await prefs.setString(_keyCurrentUsername, trimmedUser);
      await prefs.setBool(_keyIsLoggedIn, true);
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  Future<String> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCurrentUsername) ?? 'User';
  }

  /// The username from the old single-account model, if this device ever
  /// had one. Used to attribute pre-multiuser data (like favorites) to the
  /// account that actually owned it, not whichever account asks first.
  Future<String?> getLegacyUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_legacyUsername);
  }

  Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final current = await _getCurrentAccount(prefs);
    return current?.account['email'] as String?;
  }

  Future<bool> changeEmail(String newEmail) async {
    final trimmed = newEmail.trim().toLowerCase();
    final emailPattern = RegExp(r'^[\w\.\-]+@[\w\-]+\.[a-zA-Z]{2,}$');
    if (!emailPattern.hasMatch(trimmed)) return false;

    final prefs = await SharedPreferences.getInstance();
    final current = await _getCurrentAccount(prefs);
    if (current == null) return false;

    current.account['email'] = trimmed;
    await _saveUsersDb(prefs, current.db);
    return true;
  }

  Future<String?> getProfilePicturePath() async {
    final prefs = await SharedPreferences.getInstance();
    final current = await _getCurrentAccount(prefs);
    return current?.account['profilePicturePath'] as String?;
  }

  Future<void> setProfilePicturePath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await _getCurrentAccount(prefs);
    if (current == null) return;

    current.account['profilePicturePath'] = path;
    await _saveUsersDb(prefs, current.db);
  }

  Future<bool> changeUsername(String newUsername) async {
    final trimmed = newUsername.trim().toLowerCase();
    if (trimmed.isEmpty) return false;

    final prefs = await SharedPreferences.getInstance();
    final oldUsername = prefs.getString(_keyCurrentUsername);
    if (oldUsername == null) return false;
    if (trimmed == oldUsername) return true;

    final db = await _loadUsersDb(prefs);
    if (db.containsKey(trimmed) || _seedAccounts.containsKey(trimmed)) {
      return false;
    }
    final account = db.remove(oldUsername);
    if (account == null) return false;
    db[trimmed] = account;
    await _saveUsersDb(prefs, db);
    await prefs.setString(_keyCurrentUsername, trimmed);
    return true;
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await _getCurrentAccount(prefs);
    if (current == null) return false;

    if (current.account['password'] != currentPassword.trim()) return false;
    current.account['password'] = newPassword.trim();
    await _saveUsersDb(prefs, current.db);
    return true;
  }

  Future<String?> register(String username, String password) async {
    final trimmedUser = username.trim().toLowerCase();
    final trimmedPass = password.trim();

    if (trimmedUser.isEmpty) return 'Username is required';
    if (trimmedPass.length < 6) return 'Password must be at least 6 characters';

    final prefs = await SharedPreferences.getInstance();
    final db = await _loadUsersDb(prefs);
    if (db.containsKey(trimmedUser) || _seedAccounts.containsKey(trimmedUser)) {
      return 'Username is already taken';
    }

    db[trimmedUser] = {
      'password': trimmedPass,
      'email': null,
      'profilePicturePath': null,
    };
    await _saveUsersDb(prefs, db);
    await prefs.setString(_keyCurrentUsername, trimmedUser);
    await prefs.setBool(_keyIsLoggedIn, true);
    return null;
  }

  Future<void> deleteAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString(_keyCurrentUsername);
    if (username != null) {
      final db = await _loadUsersDb(prefs);
      db.remove(username);
      await _saveUsersDb(prefs, db);
    }
    await prefs.setBool(_keyIsLoggedIn, false);
  }
}
