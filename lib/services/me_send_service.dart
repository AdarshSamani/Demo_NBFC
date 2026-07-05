import 'package:flutter/material.dart';
import 'package:mehery_sender/mehery_sender.dart';

/// Single wrapper around the PushApp (mehery_sender) SDK for app-wide usage.
///
/// Follows the official PushApp-Flutter SDK integration guide:
///   1. Construct a single `Pushapp(identifier:, sandbox:)`.
///   2. Call `initializeAndSendToken()` at app start.
///   3. Call `setInAppNotification(context)` once a BuildContext is available.
///   4. Forward login / initPage / sendEvent / createOrUpdateCustomerProfile
///      calls from app code into the SDK.
class MeSendService {
  MeSendService._();

  static final MeSendService instance = MeSendService._();

  // Tenant subdomain = substring before the first `_` -> `demo`
  // Channel id sent to APIs = the full string -> `demo_1777355287597`
  static const String _defaultIdentifier = String.fromEnvironment(
    'MEHERY_IDENTIFIER',
    defaultValue: 'nbfc_1779204073520',
  );

  static const bool _sandbox = bool.fromEnvironment(
    'MEHERY_SANDBOX',
    defaultValue: true,
  );

  static const bool _developmentHost = bool.fromEnvironment(
    'MEHERY_DEVELOPMENT_HOST',
    defaultValue: false,
  );

  late final Pushapp pushapp = Pushapp(
    identifier: _defaultIdentifier,
    sandbox: _sandbox,
    developmentHost: _developmentHost,
  );

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      await pushapp.initializeAndSendToken();
      _isInitialized = true;
      debugPrint(
        '[MeSendService] initialized identifier=$_defaultIdentifier sandbox=$_sandbox developmentHost=$_developmentHost',
      );
    } catch (e) {
      debugPrint('[MeSendService] initialize failed: $e');
    }
  }

  /// Must be called once a `BuildContext` exists (post first frame)
  /// so popup / banner / PiP overlays can render.
  void setInAppNotification(BuildContext context) {
    try {
      pushapp.setInAppNotification(context);
    } catch (e) {
      debugPrint('[MeSendService] setInAppNotification failed: $e');
    }
  }

  /// Signals current screen name for in-app surface targeting + analytics.
  void initPage(String pageName) {
    try {
      pushapp.initPage(pageName);
    } catch (e) {
      debugPrint('[MeSendService] initPage failed for $pageName: $e');
    }
  }

  /// Logs the user into the PushApp SDK.
  ///
  /// The SDK refuses `login(B)` while it still has a cached session for user A
  /// (throws `Exception: Already Logged in as another user`). When that
  /// happens we transparently call `logout` to clear the stale session and
  /// retry the login once, so app-level account switches always succeed.
  Future<void> login(String userId) async {
    try {
      await pushapp.login(userId);
      debugPrint('[MeSendService] login userId=$userId');
      return;
    } catch (e) {
      final lower = e.toString().toLowerCase();
      if (!lower.contains('already logged in')) {
        debugPrint('[MeSendService] login failed: $e');
        return;
      }
      debugPrint(
        '[MeSendService] stale SDK session detected, switching to $userId',
      );
    }

    // Stale-session recovery path: force-logout, then retry login once.
    try {
      await pushapp.logout(userId);
    } catch (e) {
      debugPrint('[MeSendService] force-logout during switch failed: $e');
    }

    try {
      await pushapp.login(userId);
      debugPrint('[MeSendService] login userId=$userId (after switch)');
    } catch (e) {
      debugPrint('[MeSendService] login retry failed: $e');
    }
  }

  Future<void> logout(String userId) async {
    try {
      await pushapp.logout(userId);
      debugPrint('[MeSendService] logout userId=$userId');
    } catch (e) {
      debugPrint('[MeSendService] logout failed: $e');
    }
  }

  Future<void> sendEvent(
    String eventName, {
    Map<String, dynamic>? params,
  }) async {
    try {
      await pushapp.sendEvent(eventName, params ?? const <String, dynamic>{});
    } catch (e) {
      debugPrint('[MeSendService] sendEvent failed for $eventName: $e');
    }
  }

  /// Creates or updates the customer profile on the backend.
  /// Recommended right after a successful login.
  Future<bool> createOrUpdateCustomerProfile({
    required String userId,
    Map<String, dynamic> additionalInfo = const <String, dynamic>{},
    Map<String, dynamic> cohorts = const <String, dynamic>{},
  }) async {
    try {
      final headers = await pushapp.getDeviceHeaders();
      final deviceId = headers['X-Device-ID'] ?? '';
      final code = deviceId.isEmpty ? userId : '${userId}_$deviceId';

      var resolved = false;
      var success = false;
      await pushapp.createOrUpdateCustomerProfile(
        code: code,
        additionalInfo: additionalInfo,
        cohorts: cohorts,
        completion: (ok) {
          success = ok;
          resolved = true;
        },
      );

      // Some SDK paths invoke `completion` asynchronously; give it a brief
      // window to resolve before returning to the caller.
      if (!resolved) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }

      debugPrint(
        '[MeSendService] createOrUpdateCustomerProfile code=$code success=$success',
      );
      return success;
    } catch (e) {
      debugPrint('[MeSendService] createOrUpdateCustomerProfile failed: $e');
      return false;
    }
  }
}
