import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:mehery_sender/mehery_sender.dart';

import 'app.dart';
import 'services/auth_service.dart';
import 'services/fcm_service.dart';
import 'services/local_notification_service.dart';
import 'services/me_send_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Firebase first — required before any FirebaseMessaging call.
  await Firebase.initializeApp();

  // 2. Register the SDK-provided background handler (per integration guide).
  //    Must be registered before `runApp` so background receipts behave
  //    consistently when the app is killed.
  FirebaseMessaging.onBackgroundMessage(
    meSendFirebaseMessagingBackgroundHandler,
  );

  // 3. Local notification + FCM foreground helpers (app-specific surfaces).
  await LocalNotificationService.instance.initialize();
  await FcmService.instance.initialize();

  // 4. PushApp SDK — create instance and register device token.
  await MeSendService.instance.initialize();

  // 5. Restore persisted session if any, and re-link with the SDK.
  final isLoggedIn = await AuthService.instance.checkLoginState();
  if (isLoggedIn) {
    final userId = AuthService.instance.currentUserId;
    if (userId != null) {
      await MeSendService.instance.login(userId);
    }
  }

  runApp(FinFlowApp(isLoggedIn: isLoggedIn));
}
