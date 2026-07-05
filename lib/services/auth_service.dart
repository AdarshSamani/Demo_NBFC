import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fcm_service.dart';
import 'me_send_service.dart';

/// Single integration point for session persistence and app auth.
class AuthService {
  static AuthService? _instance;
  static AuthService get instance => _instance ??= AuthService._();
  AuthService._();

  static const String _keyIsLoggedIn = 'isLoggedIn';
  static const String _keyUserId = 'userId';
  static const String _keyUsername = 'username';
  static const String _keyFcmSubscriptions = 'fcmSubscriptions';

  String? _currentUserId;
  String? _currentUsername;

  String? get currentUserId => _currentUserId;
  String? get currentUsername => _currentUsername;
  bool get isLoggedIn => _currentUserId != null;

  /// Check SharedPreferences on app start.
  /// Returns true if user was already logged in from a previous session.
  Future<bool> checkLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    if (loggedIn) {
      _currentUserId = prefs.getString(_keyUserId);
      _currentUsername = prefs.getString(_keyUsername);
    }
    return loggedIn;
  }

  /// Logs in the user using whatever credentials they typed.
  ///
  /// Demo mode: any non-empty username + password is accepted.
  /// The typed `username` is forwarded as-is to the PushApp backend so
  /// each user shows up under their own identity in the customer registry.
  Future<bool> login(String username, String password) async {
    final trimmedUsername = username.trim();

    if (trimmedUsername.isEmpty || password.isEmpty) {
      await MeSendService.instance.sendEvent(
        'EVENT_LOGIN_FAILURE',
        params: <String, dynamic>{'user_name': trimmedUsername},
      );
      return false;
    }

    // PushApp user_id = exactly what the user typed (sanitized for safety).
    final userId = _sanitizeUserId(trimmedUsername);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserId, userId);
    await prefs.setString(_keyUsername, trimmedUsername);

    _currentUserId = userId;
    _currentUsername = trimmedUsername;

    debugPrint('[AuthService] Login success — userId: $userId');

    // PushApp SDK: identify the user (this is what shows up in the admin).
    await MeSendService.instance.login(userId);

    // PushApp SDK: recommended profile sync right after login.
    await MeSendService.instance.createOrUpdateCustomerProfile(
      userId: userId,
      additionalInfo: <String, dynamic>{'username': trimmedUsername},
      cohorts: <String, dynamic>{'segment': 'nbfc_app'},
    );

    // App event.
    await MeSendService.instance.sendEvent(
      'EVENT_LOGIN_SUCCESS',
      params: <String, dynamic>{'user_name': trimmedUsername},
    );

    // Optional/app-specific topic subscriptions kept for parity with existing
    // FCM lifecycle in this app.
    await FcmService.instance.setLoginSubscriptions(
      await _loadMetaSubscriptions(),
    );

    return true;
  }

  /// Strips characters that are unsafe for use as a backend identifier
  /// (spaces, slashes, etc.) while keeping alphanumerics, `_`, `-`, `.`, `@`.
  String _sanitizeUserId(String raw) {
    return raw.replaceAll(RegExp(r'[^A-Za-z0-9_\-.@]'), '_');
  }

  /// Logs out the user and clears all stored session data.
  Future<void> logout() async {
    final userId = _currentUserId ?? 'unknown';
    if (_currentUserId != null) {
      await MeSendService.instance.logout(userId);
    }

    final prefs = await SharedPreferences.getInstance();
    await FcmService.instance.unsubscribeAllStoredTopics();
    await MeSendService.instance.sendEvent('EVENT_LOGOUT');
    await prefs.remove(_keyIsLoggedIn);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUsername);

    _currentUserId = null;
    _currentUsername = null;

    debugPrint('[AuthService] Logout complete — userId: $userId');
  }

  Future<List<String>> _loadMetaSubscriptions() async {
    final prefs = await SharedPreferences.getInstance();
    // Mirrors mehery_admin behavior where topics are sourced from meta API.
    // NBFC currently does not call meta; allow injecting the same list via prefs.
    return prefs.getStringList(_keyFcmSubscriptions) ?? const <String>[];
  }
}
