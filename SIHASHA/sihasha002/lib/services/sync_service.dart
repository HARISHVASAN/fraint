import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import 'hive_store.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final Connectivity _connectivity = Connectivity();
  static final Uuid _uuid = const Uuid();

  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  Timer? _syncTimer;
  bool _isSyncing = false;

  // Sync configuration
  static const Duration _syncInterval = Duration(minutes: 5);
  static const int _maxRetries = 3;
  static const Duration _retryDelay = Duration(seconds: 30);

  Future<void> initialize() async {
    // Listen to connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _onConnectivityChanged,
    );

    // Start periodic sync
    _startPeriodicSync();

    // Initial sync if online
    if (await _isOnline()) {
      await performSync();
    }
  }

  void _onConnectivityChanged(ConnectivityResult result) {
    if (result != ConnectivityResult.none) {
      // Device came online, trigger sync
      performSync();
    }
  }

  void _startPeriodicSync() {
    _syncTimer = Timer.periodic(_syncInterval, (timer) async {
      if (await _isOnline() && !_isSyncing) {
        await performSync();
      }
    });
  }

  Future<bool> _isOnline() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Future<void> performSync() async {
    if (_isSyncing) return;
    
    _isSyncing = true;
    
    try {
      // Check if user is authenticated
      final user = _auth.currentUser;
      if (user == null) {
        _isSyncing = false;
        return;
      }

      // Update sync status
      await _updateSyncStatus(true);

      // Sync outbox items
      await _syncOutboxItems();

      // Sync conflicts
      await _resolveConflicts();

      // Update sync status
      await _updateSyncStatus(false);

    } catch (e) {
      print('Sync error: $e');
      await _updateSyncStatus(false, error: e.toString());
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _syncOutboxItems() async {
    final pendingItems = HiveStore.getPendingOutboxItems();
    final failedItems = HiveStore.getFailedOutboxItems();
    final allItems = [...pendingItems, ...failedItems];

    for (final item in allItems) {
      try {
        await _syncOutboxItem(item);
      } catch (e) {
        print('Failed to sync item ${item.id}: $e');
        await _markItemAsFailed(item, e.toString());
      }
    }
  }

  Future<void> _syncOutboxItem(OutboxItem item) async {
    // Mark as syncing
    final syncingItem = item.copyWith(
      status: OutboxStatus.syncing,
      lastAttemptAt: DateTime.now(),
    );
    await HiveStore.updateOutboxItem(syncingItem);

    try {
      switch (item.operation) {
        case OutboxOperation.create:
          await _createResource(item);
          break;
        case OutboxOperation.update:
          await _updateResource(item);
          break;
        case OutboxOperation.delete:
          await _deleteResource(item);
          break;
      }

      // Mark as synced
      final syncedItem = syncingItem.copyWith(
        status: OutboxStatus.synced,
        syncedAt: DateTime.now(),
        errorMessage: null,
      );
      await HiveStore.updateOutboxItem(syncedItem);

      // Update local resource sync status
      await _updateResourceSyncStatus(item.resourceType, item.resourceId, SyncStatus.synced);

    } catch (e) {
      // Mark as failed
      await _markItemAsFailed(syncingItem, e.toString());
      rethrow;
    }
  }

  Future<void> _createResource(OutboxItem item) async {
    final collection = _firestore.collection(item.resourceType.toLowerCase());
    await collection.doc(item.resourceId).set(item.data);
  }

  Future<void> _updateResource(OutboxItem item) async {
    final collection = _firestore.collection(item.resourceType.toLowerCase());
    await collection.doc(item.resourceId).update(item.data);
  }

  Future<void> _deleteResource(OutboxItem item) async {
    final collection = _firestore.collection(item.resourceType.toLowerCase());
    await collection.doc(item.resourceId).delete();
  }

  Future<void> _markItemAsFailed(OutboxItem item, String error) async {
    final failedItem = item.copyWith(
      status: OutboxStatus.failed,
      retryCount: item.retryCount + 1,
      errorMessage: error,
    );
    await HiveStore.updateOutboxItem(failedItem);
  }

  Future<void> _updateResourceSyncStatus(String resourceType, String resourceId, SyncStatus status) async {
    switch (resourceType) {
      case 'Patient':
        final patient = HiveStore.getPatient(resourceId);
        if (patient != null) {
          await HiveStore.savePatient(patient.copyWith(syncStatus: status));
        }
        break;
      case 'Encounter':
        final encounter = HiveStore.getEncounter(resourceId);
        if (encounter != null) {
          await HiveStore.saveEncounter(encounter.copyWith(syncStatus: status));
        }
        break;
      case 'Immunization':
        final immunization = HiveStore.getImmunization(resourceId);
        if (immunization != null) {
          await HiveStore.saveImmunization(immunization.copyWith(syncStatus: status));
        }
        break;
      case 'Observation':
        final observation = HiveStore.getObservation(resourceId);
        if (observation != null) {
          await HiveStore.saveObservation(observation.copyWith(syncStatus: status));
        }
        break;
      case 'CarePlan':
        final carePlan = HiveStore.getCarePlan(resourceId);
        if (carePlan != null) {
          await HiveStore.saveCarePlan(carePlan.copyWith(syncStatus: status));
        }
        break;
      case 'Reminder':
        final reminder = HiveStore.getReminder(resourceId);
        if (reminder != null) {
          await HiveStore.saveReminder(reminder.copyWith(syncStatus: status));
        }
        break;
      case 'ConsentRecord':
        final consent = HiveStore.getConsent(resourceId);
        if (consent != null) {
          await HiveStore.saveConsent(consent.copyWith(syncStatus: status));
        }
        break;
    }
  }

  Future<void> _resolveConflicts() async {
    // Implementation for conflict resolution
    // This would check for conflicts between local and remote data
    // and apply resolution strategies
  }

  Future<void> _updateSyncStatus(bool isOnline, {String? error}) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final now = DateTime.now();
    final currentStatus = HiveStore.getSyncStatus(userId);
    
    final pendingCount = HiveStore.getPendingOutboxItems().length;
    final failedCount = HiveStore.getFailedOutboxItems().length;
    final syncedCount = HiveStore.getStatistics()['outbox_items']! - pendingCount - failedCount;

    final newStatus = SyncStatus(
      userId: userId,
      lastSyncAt: isOnline ? now : (currentStatus?.lastSyncAt ?? now),
      pendingCount: pendingCount,
      syncedCount: syncedCount,
      failedCount: failedCount,
      isOnline: isOnline,
      lastOnlineAt: isOnline ? now : currentStatus?.lastOnlineAt,
      lastOfflineAt: !isOnline ? now : currentStatus?.lastOfflineAt,
      lastError: error,
    );

    await HiveStore.updateSyncStatus(newStatus);
  }

  // Public methods for adding items to outbox
  Future<void> createPatient(Patient patient) async {
    await HiveStore.savePatient(patient);
    await _addToOutbox(patient.id, 'Patient', OutboxOperation.create, patient.toJson());
  }

  Future<void> updatePatient(Patient patient) async {
    await HiveStore.savePatient(patient);
    await _addToOutbox(patient.id, 'Patient', OutboxOperation.update, patient.toJson());
  }

  Future<void> deletePatient(String patientId) async {
    await HiveStore.deletePatient(patientId);
    await _addToOutbox(patientId, 'Patient', OutboxOperation.delete, {});
  }

  Future<void> createEncounter(Encounter encounter) async {
    await HiveStore.saveEncounter(encounter);
    await _addToOutbox(encounter.id, 'Encounter', OutboxOperation.create, encounter.toJson());
  }

  Future<void> updateEncounter(Encounter encounter) async {
    await HiveStore.saveEncounter(encounter);
    await _addToOutbox(encounter.id, 'Encounter', OutboxOperation.update, encounter.toJson());
  }

  Future<void> createImmunization(Immunization immunization) async {
    await HiveStore.saveImmunization(immunization);
    await _addToOutbox(immunization.id, 'Immunization', OutboxOperation.create, immunization.toJson());
  }

  Future<void> updateImmunization(Immunization immunization) async {
    await HiveStore.saveImmunization(immunization);
    await _addToOutbox(immunization.id, 'Immunization', OutboxOperation.update, immunization.toJson());
  }

  Future<void> createReminder(Reminder reminder) async {
    await HiveStore.saveReminder(reminder);
    await _addToOutbox(reminder.id, 'Reminder', OutboxOperation.create, reminder.toJson());
  }

  Future<void> updateReminder(Reminder reminder) async {
    await HiveStore.saveReminder(reminder);
    await _addToOutbox(reminder.id, 'Reminder', OutboxOperation.update, reminder.toJson());
  }

  Future<void> _addToOutbox(String resourceId, String resourceType, OutboxOperation operation, Map<String, dynamic> data) async {
    final item = OutboxItem(
      id: _uuid.v4(),
      resourceType: resourceType,
      resourceId: resourceId,
      operation: operation,
      data: data,
      createdAt: DateTime.now(),
      userId: _auth.currentUser?.uid,
      deviceId: await _getDeviceId(),
    );

    await HiveStore.addToOutbox(item);
  }

  Future<String> _getDeviceId() async {
    // Get or create device ID
    // This would typically use device_info_plus package
    return 'device_${DateTime.now().millisecondsSinceEpoch}';
  }

  // Manual sync trigger
  Future<void> forceSync() async {
    await performSync();
  }

  // Get sync status
  SyncStatus? getSyncStatus() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return null;
    return HiveStore.getSyncStatus(userId);
  }

  // Get pending items count
  int getPendingItemsCount() {
    return HiveStore.getPendingOutboxItems().length;
  }

  // Get failed items count
  int getFailedItemsCount() {
    return HiveStore.getFailedOutboxItems().length;
  }

  // Check if sync is in progress
  bool get isSyncing => _isSyncing;

  // Dispose resources
  void dispose() {
    _connectivitySubscription?.cancel();
    _syncTimer?.cancel();
  }
}
