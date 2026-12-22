import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class NotificationService extends GetxService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  @override
  void onInit() {
    super.onInit();
    init();
  }

  Future<void> init() async {
    // FCM topics and background handlers are not supported on Flutter Web
    if (kIsWeb) {
      if (kDebugMode) {
        print("NotificationService: Push notifications skipped on Web.");
      }
      return;
    }

    try {
      final isSupported = await _fcm.isSupported();
      if (!isSupported) return;

      // 1. Request permissions (iOS + Android 13+) with timeout to prevent hanging
      NotificationSettings settings = await _fcm
          .requestPermission(
            alert: true,
            badge: true,
            sound: true,
          )
          .timeout(const Duration(seconds: 4));

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        if (kDebugMode) print('User granted permission');

        // 2. Subscribe to "all" topic for broadcasts (Android/iOS only)
        await _fcm.subscribeToTopic("all");

        // 3. Foreground messages (FCM)
        FirebaseMessaging.onMessage.listen((RemoteMessage message) {
          if (message.notification != null) {
            Get.snackbar(
              message.notification!.title ?? "Notification",
              message.notification!.body ?? "",
              snackPosition: SnackPosition.TOP,
              backgroundColor: const Color(0xFF1A1A1A),
              colorText: Colors.white,
            );
          }
        });
      }
    } catch (e) {
      if (kDebugMode) print("Notification init error: $e");
    }
  }
}
