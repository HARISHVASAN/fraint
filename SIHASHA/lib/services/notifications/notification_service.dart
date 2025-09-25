import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/vaccination_model.dart';
import '../../data/models/patient_model.dart';
import '../database/hive_service.dart';

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Request permissions
      await _requestPermissions();

      // Configure Firebase messaging
      await _configureFirebaseMessaging();

      // Set up background message handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      _initialized = true;
    } catch (e) {
      throw Exception('Failed to initialize notifications: $e');
    }
  }

  static Future<void> _requestPermissions() async {
    // Request notification permission
    await Permission.notification.request();
    
    // Request location permission for emergency features
    await Permission.location.request();
    
    // Request SMS permission for emergency alerts
    await Permission.sms.request();
  }

  static Future<void> _configureFirebaseMessaging() async {
    // Request permission for iOS
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Get FCM token
    final token = await _firebaseMessaging.getToken();
    print('FCM Token: $token');

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification taps
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
  }

  // Show vaccination reminder (simplified for web)
  static Future<void> showVaccinationReminder(VaccinationModel vaccination) async {
    final patient = await HiveService.getPatient(vaccination.patientId);
    if (patient == null) return;

    // For web, we'll just print to console
    print('Vaccination Reminder: ${patient.name} - ${vaccination.vaccineName} is due on ${_formatDate(vaccination.scheduledDate)}');
  }

  // Show checkup reminder (simplified for web)
  static Future<void> showCheckupReminder(PatientModel patient, DateTime dueDate) async {
    // For web, we'll just print to console
    print('Checkup Reminder: ${patient.name} has a checkup due on ${_formatDate(dueDate)}');
  }

  // Show emergency alert (simplified for web)
  static Future<void> showEmergencyAlert(PatientModel patient, String message) async {
    // For web, we'll just print to console
    print('EMERGENCY ALERT: ${patient.name}: $message');
  }

  // Show sync status notification (simplified for web)
  static Future<void> showSyncStatusNotification(String message, bool isSuccess) async {
    // For web, we'll just print to console
    print('Sync Status: $message');
  }

  // Schedule vaccination reminders
  static Future<void> scheduleVaccinationReminders() async {
    final vaccinations = await HiveService.getDueVaccinations();
    
    for (final vaccination in vaccinations) {
      if (vaccination.isDueSoon) {
        await showVaccinationReminder(vaccination);
      }
    }
  }

  // Schedule checkup reminders
  static Future<void> scheduleCheckupReminders() async {
    final patients = await HiveService.getAllPatients();
    
    for (final patient in patients) {
      // Check for ANC checkups
      if (patient.isPregnant && patient.expectedDeliveryDate != null) {
        final weeksUntilDelivery = patient.expectedDeliveryDate!
            .difference(DateTime.now())
            .inDays ~/ 7;
        
        // Schedule reminders for important ANC visits
        if (weeksUntilDelivery <= 36 && weeksUntilDelivery >= 0) {
          final nextCheckup = DateTime.now().add(const Duration(days: 7));
          await showCheckupReminder(patient, nextCheckup);
        }
      }
    }
  }

  // Send emergency SMS (simplified for web)
  static Future<void> sendEmergencySMS(PatientModel patient, String message) async {
    try {
      // This would typically use a third-party SMS service
      // For demo purposes, we'll just show a notification
      await showEmergencyAlert(patient, message);
      
      // In a real implementation, you would:
      // 1. Get patient's location using Geolocator
      // 2. Send SMS to emergency contacts
      // 3. Log the emergency event
      
      final position = await Geolocator.getCurrentPosition();
      print('Emergency SMS sent for ${patient.name} at ${position.latitude}, ${position.longitude}');
    } catch (e) {
      print('Failed to send emergency SMS: $e');
    }
  }

  // Handle foreground messages
  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    print('Received foreground message: ${message.messageId}');
  }

  // Handle notification taps
  static Future<void> _handleNotificationTap(RemoteMessage message) async {
    print('Notification tapped: ${message.messageId}');
    // Handle navigation based on notification data
  }

  // Cancel all notifications (simplified for web)
  static Future<void> cancelAllNotifications() async {
    // For web, this is a no-op
  }

  // Cancel specific notification (simplified for web)
  static Future<void> cancelNotification(int id) async {
    // For web, this is a no-op
  }

  // Get FCM token
  static Future<String?> getFCMToken() async {
    return await _firebaseMessaging.getToken();
  }

  // Subscribe to topic
  static Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
  }

  // Unsubscribe from topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
  }

  // Helper method to format dates
  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

// Background message handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling background message: ${message.messageId}');
  // Handle background messages here
}