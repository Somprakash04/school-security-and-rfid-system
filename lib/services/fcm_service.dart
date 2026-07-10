// lib/services/fcm_service.dart
//
// Handles Firebase Cloud Messaging:
//  - Request notification permission
//  - Get & refresh FCM token
//  - Handle foreground / background / terminated messages
//  - Route tap actions to the right screen

import 'dart:async';

class FCMService {
  FCMService._();
  static final FCMService instance = FCMService._();

  final _notifCtrl = StreamController<_FCMPayload>.broadcast();
  Stream<_FCMPayload> get onMessage => _notifCtrl.stream;

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  Future<void> init() async {
    // ── Real Firebase implementation ──────────────────
    // final messaging = FirebaseMessaging.instance;
    //
    // final settings = await messaging.requestPermission(
    //   alert:   true,
    //   badge:   true,
    //   sound:   true,
    //   provisional: false,
    // );
    //
    // if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    //   _fcmToken = await messaging.getToken();
    //   messaging.onTokenRefresh.listen((token) => _fcmToken = token);
    //
    //   // Foreground messages
    //   FirebaseMessaging.onMessage.listen(_handleMessage);
    //
    //   // Background tap
    //   FirebaseMessaging.onMessageOpenedApp.listen(_handleTap);
    //
    //   // Terminated tap
    //   final initial = await messaging.getInitialMessage();
    //   if (initial != null) _handleTap(initial);
    // }

    // Mock token for development
    _fcmToken = 'mock_fcm_token_${DateTime.now().millisecondsSinceEpoch}';
  }

  void _handleMessage(dynamic message) {
    // final data = message.data;
    // _notifCtrl.add(_FCMPayload.fromMap(data));
  }

  void _handleTap(dynamic message) {
    // Navigate based on message type
    // final type = message.data['type'];
    // switch (type) {
    //   case 'entry_scan':  router.push('/parent/history'); break;
    //   case 'unknown_scan':router.push('/admin/security'); break;
    //   case 'absent':      router.push('/admin/students'); break;
    // }
  }

  void dispose() => _notifCtrl.close();
}

class _FCMPayload {
  final String type;
  final String title;
  final String body;
  final Map<String, dynamic> data;

  const _FCMPayload({
    required this.type,
    required this.title,
    required this.body,
    required this.data,
  });
}
