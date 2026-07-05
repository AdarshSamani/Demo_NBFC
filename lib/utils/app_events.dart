import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/me_send_service.dart';

Future<void> openMehery() async {
  final uri = Uri.parse('https://www.mehery.com/');
  try {
    if (await canLaunchUrl(uri)) {
      final openedInApp = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      if (!openedInApp) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } else {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  } catch (e) {
    debugPrint('[EVENT] openMehery failed: $e');
  }
}

class AppEvents {
  static Future<void> trackEvent(String eventName, {Map? params}) async {
    final sdkParams = <String, dynamic>{};
    if (params != null) {
      params.forEach((key, value) => sdkParams[key.toString()] = value);
    }
    await MeSendService.instance.sendEvent(eventName, params: sdkParams);
    debugPrint('[EVENT] $eventName ${params != null ? '| $params' : ''}');
  }

  static Future<void> trackEventAndOpen(String eventName, {Map? params}) async {
    await trackEvent(eventName, params: params);
    await openMehery();
  }
}
