import 'dart:async';
import 'package:sihasha_healthcare/data/models/patient_model.dart';
import 'package:sihasha_healthcare/services/database/hive_service.dart';
import 'package:sihasha_healthcare/services/database/supabase_service.dart';
import 'package:sihasha_healthcare/services/connectivity_service.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  static SyncService get instance => _instance;

  SyncService._internal();

  final SupabaseService _supabaseService = SupabaseService();
  StreamSubscription<bool>? _connectivitySubscription;
  bool _isSyncing = false;

  void startAutoSync() {
    print('🔄 Starting auto-sync service...');
    
    // Start listening to connectivity changes
    ConnectivityService.instance.startListening();
    
    _connectivitySubscription = ConnectivityService.instance.connectivityStream.listen(
      (bool isConnected) {
        if (isConnected && !_isSyncing) {
          print('🌐 Internet detected, starting sync...');
          _syncOfflineData();
        } else if (!isConnected) {
          print('📱 No internet connection, working offline');
        }
      },
    );
  }

  void stopAutoSync() {
    print('⏹️ Stopping auto-sync service...');
    _connectivitySubscription?.cancel();
    ConnectivityService.instance.stopListening();
  }

  Future<void> _syncOfflineData() async {
    if (_isSyncing) return;
    _isSyncing = true;
    
    print('🔄 Starting data synchronization...');

    try {
      // Get all patients from local storage
      final List<PatientModel> localPatients = await HiveService.getAllPatients();
      print('📱 Found ${localPatients.length} patients in local storage');

      int syncedCount = 0;
      int failedCount = 0;

      for (var patient in localPatients) {
        try {
          // Try to sync to Supabase
          await _supabaseService.createPatient(patient);
          syncedCount++;
          print('✅ Synced patient: ${patient.name}');
        } catch (e) {
          failedCount++;
          print('❌ Failed to sync patient ${patient.name}: $e');
        }
      }

      print('🔄 Sync completed: $syncedCount synced, $failedCount failed');
      
    } catch (e) {
      print('❌ Error during synchronization: $e');
    } finally {
      _isSyncing = false;
    }
  }

  // Manually trigger sync
  Future<void> triggerSync() async {
    print('🔄 Manual sync triggered...');
    await _syncOfflineData();
  }

  // Check sync status
  bool get isSyncing => _isSyncing;

  void dispose() {
    stopAutoSync();
  }
}