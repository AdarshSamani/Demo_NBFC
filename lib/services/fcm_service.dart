import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'local_notification_service.dart';

class FcmService {
  FcmService._();

  static final FcmService instance = FcmService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  bool _isInitialized = false;
  static const String _defaultTopic = 'topic_pushapp_all_flutter';
  static const String _topicListPrefKey = 'topicList';

  Future<void> initialize() async {
    if (_isInitialized) return;

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    debugPrint('[FCM] permission status: ${settings.authorizationStatus}');

    await _printAndSetupTokenLifecycle();
    await _subscribeToTopics(<String>{_defaultTopic});

    _messaging.onTokenRefresh.listen((token) async {
      debugPrint('[FCM] token refreshed: $token');
      await _subscribeToTopics(<String>{_defaultTopic});
    });

    FirebaseMessaging.onMessage.listen((message) async {
      debugPrint(
        '[FCM] foreground message id=${message.messageId} '
        'title=${message.notification?.title} body=${message.notification?.body} '
        'data=${message.data}',
      );

      await LocalNotificationService.instance.show(
        title: message.notification?.title ?? 'FinFlow',
        body: message.notification?.body ?? 'You have a new update',
        data: message.data,
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint(
        '[FCM] onMessageOpenedApp messageId=${message.messageId} data=${message.data}',
      );
    });

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint(
        '[FCM] initial message from terminated state '
        'id=${initialMessage.messageId} data=${initialMessage.data}',
      );
    }

    _isInitialized = true;
  }

  Future<void> setLoginSubscriptions(List<String> subscriptions) async {
    final topics = <String>{
      _defaultTopic,
      ...subscriptions
          .map((s) => s.trim().replaceAll('/topics/', ''))
          .where((s) => s.isNotEmpty),
    };
    await _messaging.setAutoInitEnabled(true);
    await _subscribeToTopics(topics);
  }

  Future<void> unsubscribeAllStoredTopics() async {
    final prefs = await SharedPreferences.getInstance();
    final topics = prefs.getStringList(_topicListPrefKey) ?? const <String>[];
    for (final topic in topics) {
      try {
        await _messaging.unsubscribeFromTopic(topic);
        debugPrint('[FCM] unsubscribed from topic: $topic');
      } catch (e) {
        debugPrint('[FCM] failed to unsubscribe from $topic: $e');
      }
    }
    await prefs.remove(_topicListPrefKey);
  }

  Future<void> _subscribeToTopics(Set<String> topics) async {
    final prefs = await SharedPreferences.getInstance();
    final subscribedTopics = <String>[];

    for (final topic in topics) {
      try {
        await _messaging.subscribeToTopic(topic);
        subscribedTopics.add(topic);
        debugPrint('[FCM] subscribed to topic: $topic');
      } catch (e) {
        debugPrint('[FCM] failed to subscribe to $topic: $e');
      }
    }
    await prefs.setStringList(_topicListPrefKey, subscribedTopics);
  }

  Future<void> _printAndSetupTokenLifecycle() async {
    if (Platform.isIOS) {
      const maxRetries = 10;
      const retryDelay = Duration(seconds: 2);
      for (var attempt = 0; attempt < maxRetries; attempt++) {
        final apnsToken = await _messaging.getAPNSToken();
        if (apnsToken != null && apnsToken.isNotEmpty) {
          debugPrint('[FCM] APNS token: $apnsToken');
          break;
        }
        await Future<void>.delayed(retryDelay);
      }
    }

    final token = await _messaging.getToken();
    debugPrint('[FCM] token: $token');
  }
}
