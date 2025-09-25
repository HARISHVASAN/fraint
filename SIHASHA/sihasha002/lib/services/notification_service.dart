import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/models.dart';
import 'hive_store.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  static bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Request permissions
    await _requestPermissions();

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Initialize Firebase messaging
    await _initializeFirebaseMessaging();

    _isInitialized = true;
  }

  Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      final status = await Permission.notification.request();
      if (status != PermissionStatus.granted) {
        throw Exception('Notification permission denied');
      }
    } else if (Platform.isIOS) {
      final status = await Permission.notification.request();
      if (status != PermissionStatus.granted) {
        throw Exception('Notification permission denied');
      }
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channels for Android
    if (Platform.isAndroid) {
      await _createNotificationChannels();
    }
  }

  Future<void> _createNotificationChannels() async {
    const androidPlugin = AndroidFlutterLocalNotificationsPlugin();
    
    // Immunization reminders channel
    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        'immunization_reminders',
        'Immunization Reminders',
        description: 'Notifications for upcoming immunization appointments',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    // ANC reminders channel
    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        'anc_reminders',
        'ANC Reminders',
        description: 'Notifications for ANC visit appointments',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    // PMSMA reminders channel
    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        'pmsma_reminders',
        'PMSMA Reminders',
        description: 'Notifications for PMSMA day appointments',
        importance: Importance.max,
        priority: Priority.max,
      ),
    );

    // Sync notifications channel
    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        'sync_notifications',
        'Sync Notifications',
        description: 'Notifications about data synchronization',
        importance: Importance.low,
        priority: Priority.low,
      ),
    );

    // Emergency alerts channel
    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        'emergency_alerts',
        'Emergency Alerts',
        description: 'Emergency and urgent notifications',
        importance: Importance.max,
        priority: Priority.max,
      ),
    );
  }

  Future<void> _initializeFirebaseMessaging() async {
    // Request permission for iOS
    if (Platform.isIOS) {
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      
      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        throw Exception('Firebase messaging permission denied');
      }
    }

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification taps when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Get FCM token
    final token = await _firebaseMessaging.getToken();
    if (token != null) {
      await _saveFCMToken(token);
    }

    // Listen for token refresh
    _firebaseMessaging.onTokenRefresh.listen(_saveFCMToken);
  }

  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    // Handle background message
    print('Background message: ${message.messageId}');
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    // Show local notification when app is in foreground
    await showLocalNotification(
      title: message.notification?.title ?? 'New Message',
      body: message.notification?.body ?? '',
      payload: message.data.toString(),
    );
  }

  Future<void> _handleNotificationTap(RemoteMessage message) async {
    // Handle notification tap when app is in background
    print('Notification tapped: ${message.messageId}');
  }

  Future<void> _saveFCMToken(String token) async {
    // Save FCM token to local storage and sync to server
    // This would typically be saved to user profile
    print('FCM Token: $token');
  }

  Future<void> _onNotificationTapped(NotificationResponse response) async {
    // Handle local notification tap
    print('Local notification tapped: ${response.payload}');
  }

  // Local notification methods
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    int? id,
    String? channelId,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'default',
      'Default Channel',
      channelDescription: 'Default notification channel',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      details,
      payload: payload,
    );
  }

  Future<void> showImmunizationReminder(Reminder reminder) async {
    final settings = HiveStore.getNotificationSettings(reminder.ashaWorkerId ?? '');
    if (settings?.immunizationReminders != true) return;

    await showLocalNotification(
      title: 'Immunization Due',
      body: '${reminder.title}: ${reminder.description}',
      payload: 'immunization:${reminder.id}',
      channelId: 'immunization_reminders',
    );
  }

  Future<void> showANCReminder(Reminder reminder) async {
    final settings = HiveStore.getNotificationSettings(reminder.ashaWorkerId ?? '');
    if (settings?.ancReminders != true) return;

    await showLocalNotification(
      title: 'ANC Visit Due',
      body: '${reminder.title}: ${reminder.description}',
      payload: 'anc:${reminder.id}',
      channelId: 'anc_reminders',
    );
  }

  Future<void> showPMSMAReminder(Reminder reminder) async {
    final settings = HiveStore.getNotificationSettings(reminder.ashaWorkerId ?? '');
    if (settings?.pmsmaReminders != true) return;

    await showLocalNotification(
      title: 'PMSMA Day',
      body: '${reminder.title}: ${reminder.description}',
      payload: 'pmsma:${reminder.id}',
      channelId: 'pmsma_reminders',
    );
  }

  Future<void> showSyncNotification(String message) async {
    await showLocalNotification(
      title: 'Sync Update',
      body: message,
      payload: 'sync',
      channelId: 'sync_notifications',
    );
  }

  Future<void> showEmergencyAlert(String title, String message) async {
    await showLocalNotification(
      title: title,
      body: message,
      payload: 'emergency',
      channelId: 'emergency_alerts',
    );
  }

  // Scheduled notifications
  Future<void> scheduleReminder(Reminder reminder) async {
    final settings = HiveStore.getNotificationSettings(reminder.ashaWorkerId ?? '');
    if (settings == null) return;

    // Schedule notification for each reminder hour
    for (final hour in settings.reminderHours) {
      final scheduledTime = DateTime(
        reminder.dueDate.year,
        reminder.dueDate.month,
        reminder.dueDate.day,
        hour,
      );

      if (scheduledTime.isAfter(DateTime.now())) {
        await _scheduleNotification(
          id: reminder.id.hashCode + hour,
          title: reminder.title,
          body: reminder.description,
          scheduledTime: scheduledTime,
          payload: 'reminder:${reminder.id}',
        );
      }
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'scheduled',
      'Scheduled Notifications',
      channelDescription: 'Scheduled notification channel',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.zonedSchedule(
      id,
      title,
      body,
      scheduledTime,
      details,
      payload: payload,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelReminder(String reminderId) async {
    // Cancel all scheduled notifications for this reminder
    final settings = HiveStore.getNotificationSettings('');
    if (settings != null) {
      for (final hour in settings.reminderHours) {
        await _localNotifications.cancel(reminderId.hashCode + hour);
      }
    }
  }

  Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  // Push notification methods
  Future<void> sendPushNotification({
    required String title,
    required String body,
    required String targetUserId,
    Map<String, String>? data,
  }) async {
    // This would typically send via FCM admin SDK from backend
    // For now, we'll just show a local notification
    await showLocalNotification(
      title: title,
      body: body,
      payload: data?.toString(),
    );
  }

  Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
  }

  // Utility methods
  Future<bool> areNotificationsEnabled() async {
    if (Platform.isAndroid) {
      return await Permission.notification.isGranted;
    } else if (Platform.isIOS) {
      final settings = await _firebaseMessaging.getNotificationSettings();
      return settings.authorizationStatus == AuthorizationStatus.authorized;
    }
    return false;
  }

  Future<void> openNotificationSettings() async {
    await openAppSettings();
  }

  Future<String?> getFCMToken() async {
    return await _firebaseMessaging.getToken();
  }
}
