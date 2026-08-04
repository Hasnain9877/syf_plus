import '/pages/mydownloads.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../utils/utils.dart';
import '../main.dart';

// Required top-level function for background notification handling (flutter_local_notifications v18+)
@pragma('vm:entry-point')
void _onBackgroundNotification(NotificationResponse response) {
  printLog("Background notification: ${response.payload}");
  // Navigation is handled when the app resumes via getNotificationAppLaunchDetails
}

class PushNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const DarwinNotificationDetails _iosDetails =
      DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

  static Future<void> init() async {
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('ic_stat_onesignal_default');

    final DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    final InitializationSettings settings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        _handleNotificationResponse(response.payload);
      },
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotification,
    );

    // Handle tap when app was fully terminated
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      _handleNotificationResponse(launchDetails?.notificationResponse?.payload);
    }

    // Android 13+ requires runtime permission for notifications
    try {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidImpl?.requestNotificationsPermission();
    } catch (_) {}

    // iOS: explicitly request notification permissions
    try {
      final iosImpl = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      await iosImpl?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (_) {}
  }

  static void _handleNotificationResponse(String? payload) {
    if (payload == 'goto_downloads') {
      navigatorKey.currentState?.push(
        Utils.pageRoute(const MyDownloads(), 200),
      );
    }
  }

  static Future<void> showProgress(
    int id,
    String title,
    String body,
    int progress,
  ) async {
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'download_channel',
          'Downloads',
          icon: "ic_stat_onesignal_default",
          channelDescription: 'Shows download progress',
          importance: Importance.max,
          priority: Priority.high,
          onlyAlertOnce: true,
          showProgress: true,
          maxProgress: 100,
          progress: progress,
          ongoing: false,
        );

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: androidDetails,
        iOS: _iosDetails,
      ),
      payload: 'goto_downloads',
    );
  }

  static Future<void> showCompleted(
    int id,
    String title,
    String body, {
    int? tabIndex,
  }) async {
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'download_channel',
          'Downloads',
          icon: "ic_stat_onesignal_default",
          channelDescription: 'Shows download progress',
          importance: Importance.high,
          ongoing: false,
          priority: Priority.high,
        );

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: androidDetails,
        iOS: _iosDetails,
      ),
      payload: 'goto_downloads',
    );
  }

  static Future<void> showFailed(int id, String title, String body) async {
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'download_channel',
          'Downloads',
          channelDescription: 'Shows download progress',
          icon: "ic_stat_onesignal_default",
          importance: Importance.high,
          ongoing: false,
          priority: Priority.high,
        );

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: androidDetails,
        iOS: _iosDetails,
      ),
      payload: 'goto_downloads',
    );
  }
}
