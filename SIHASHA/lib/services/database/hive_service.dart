import 'package:hive_flutter/hive_flutter.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:typed_data';

import '../../core/constants/app_constants.dart';
import '../../data/models/patient_model.dart';
import '../../data/models/user_model.dart';
import '../../data/models/medical_record_model.dart';
import '../../data/models/vaccination_model.dart';

class HiveService {
  static late Box<Map> _patientBox;
  static late Box<UserModel> _userBox;
  static late Box<MedicalRecordModel> _medicalRecordBox;
  static late Box<VaccinationModel> _vaccinationBox;
  static late Box<Map> _syncStatusBox;
  
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Register adapters
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(UserModelAdapter());
      }
      
      // Map adapter is built-in, no need to register

      // Open boxes - try with encryption first, fallback without if it fails
      try {
        final encryptionKey = _generateEncryptionKey();
        
        _patientBox = await Hive.openBox<Map>(
          AppConstants.patientBoxName,
          encryptionCipher: HiveAesCipher(encryptionKey),
        );
        
        _userBox = await Hive.openBox<UserModel>(
          AppConstants.userBoxName,
          encryptionCipher: HiveAesCipher(encryptionKey),
        );
        
        _syncStatusBox = await Hive.openBox<Map>(
          AppConstants.syncStatusBoxName,
          encryptionCipher: HiveAesCipher(encryptionKey),
        );
        
        print('✅ Hive database initialized successfully with encryption');
      } catch (e) {
        print('⚠️ Failed to initialize with encryption, trying without: $e');
        
        // Fallback without encryption
        _patientBox = await Hive.openBox<Map>(AppConstants.patientBoxName);
        _userBox = await Hive.openBox<UserModel>(AppConstants.userBoxName);
        _syncStatusBox = await Hive.openBox<Map>(AppConstants.syncStatusBoxName);
        
        print('✅ Hive database initialized successfully without encryption');
      }

      _initialized = true;
      print('✅ HiveService initialization completed');
    } catch (e) {
      print('❌ Failed to initialize Hive database: $e');
      throw Exception('Failed to initialize Hive database: $e');
    }
  }

  static Uint8List _generateEncryptionKey() {
    // In production, this should be stored securely or derived from user credentials
    final key = 'SIHASHA_HEALTHCARE_ENCRYPTION_KEY_2024';
    return Uint8List.fromList(sha256.convert(utf8.encode(key)).bytes);
  }

  // Patient operations
  static Future<void> savePatient(PatientModel patient) async {
    if (!_initialized) {
      await initialize();
    }
    await _patientBox.put(patient.id, patient.toJson());
    await _updateSyncStatus(patient.id, 'pending');
  }

  static Future<PatientModel?> getPatient(String id) async {
    if (!_initialized) {
      await initialize();
    }
    final patientData = _patientBox.get(id);
    if (patientData == null) return null;
    return PatientModel.fromJson(Map<String, dynamic>.from(patientData));
  }

  static Future<List<PatientModel>> getAllPatients() async {
    if (!_initialized) {
      await initialize();
    }
    return _patientBox.values
        .map((data) => PatientModel.fromJson(Map<String, dynamic>.from(data)))
        .toList();
  }

  static Future<List<PatientModel>> getPatientsByASHAWorker(String ashaWorkerId) async {
    return _patientBox.values
        .map((data) => PatientModel.fromJson(Map<String, dynamic>.from(data)))
        .where((patient) => patient.registeredBy == ashaWorkerId)
        .toList();
  }

  static Future<void> deletePatient(String id) async {
    await _patientBox.delete(id);
    await _syncStatusBox.delete(id);
  }

  // User operations
  static Future<void> saveUser(UserModel user) async {
    await _userBox.put(user.id, user);
    await _updateSyncStatus(user.id, 'pending');
  }

  static Future<UserModel?> getUser(String id) async {
    return _userBox.get(id);
  }

  static Future<UserModel?> getUserByPhone(String phoneNumber) async {
    return _userBox.values
        .where((user) => user.phoneNumber == phoneNumber)
        .firstOrNull;
  }

  static Future<List<UserModel>> getAllUsers() async {
    return _userBox.values.toList();
  }

  static Future<List<UserModel>> getUsersByRole(String role) async {
    return _userBox.values
        .where((user) => user.role == role)
        .toList();
  }

  // Medical Record operations
  static Future<void> saveMedicalRecord(MedicalRecordModel record) async {
    await _medicalRecordBox.put(record.id, record);
    await _updateSyncStatus(record.id, 'pending');
  }

  static Future<MedicalRecordModel?> getMedicalRecord(String id) async {
    return _medicalRecordBox.get(id);
  }

  static Future<List<MedicalRecordModel>> getMedicalRecordsByPatient(String patientId) async {
    return _medicalRecordBox.values
        .where((record) => record.patientId == patientId)
        .toList();
  }

  static Future<List<MedicalRecordModel>> getMedicalRecordsByUser(String userId) async {
    return _medicalRecordBox.values
        .where((record) => record.recordedBy == userId)
        .toList();
  }

  static Future<List<MedicalRecordModel>> getEmergencyRecords() async {
    return _medicalRecordBox.values
        .where((record) => record.isEmergency)
        .toList();
  }

  // Vaccination operations
  static Future<void> saveVaccination(VaccinationModel vaccination) async {
    await _vaccinationBox.put(vaccination.id, vaccination);
    await _updateSyncStatus(vaccination.id, 'pending');
  }

  static Future<VaccinationModel?> getVaccination(String id) async {
    return _vaccinationBox.get(id);
  }

  static Future<List<VaccinationModel>> getVaccinationsByPatient(String patientId) async {
    return _vaccinationBox.values
        .where((vaccination) => vaccination.patientId == patientId)
        .toList();
  }

  static Future<List<VaccinationModel>> getDueVaccinations() async {
    final now = DateTime.now();
    return _vaccinationBox.values
        .where((vaccination) => 
            vaccination.status == 'scheduled' && 
            vaccination.dueDate.isBefore(now.add(const Duration(days: 7))))
        .toList();
  }

  static Future<List<VaccinationModel>> getOverdueVaccinations() async {
    final now = DateTime.now();
    return _vaccinationBox.values
        .where((vaccination) => 
            vaccination.status == 'scheduled' && 
            vaccination.dueDate.isBefore(now))
        .toList();
  }

  // Sync operations
  static Future<void> _updateSyncStatus(String id, String status) async {
    await _syncStatusBox.put(id, {
      'status': status,
      'lastUpdated': DateTime.now().toIso8601String(),
    });
  }

  static Future<Map<String, dynamic>?> getSyncStatus(String id) async {
    final result = _syncStatusBox.get(id);
    if (result != null) {
      return Map<String, dynamic>.from(result);
    }
    return null;
  }

  static Future<List<String>> getPendingSyncIds() async {
    if (!_initialized) {
      await initialize();
    }
    final pendingIds = <String>[];
    
    // Check patients
    for (final patientData in _patientBox.values) {
      final patient = Map<String, dynamic>.from(patientData);
      if (patient['syncStatus'] == 'pending') {
        pendingIds.add(patient['id']);
      }
    }
    
    // Check users
    for (final user in _userBox.values) {
      if (user.syncStatus == 'pending') {
        pendingIds.add(user.id);
      }
    }
    
    // Check medical records
    for (final record in _medicalRecordBox.values) {
      if (record.syncStatus == 'pending') {
        pendingIds.add(record.id);
      }
    }
    
    // Check vaccinations
    for (final vaccination in _vaccinationBox.values) {
      if (vaccination.syncStatus == 'pending') {
        pendingIds.add(vaccination.id);
      }
    }
    
    return pendingIds;
  }

  static Future<void> markAsSynced(String id) async {
    if (!_initialized) {
      await initialize();
    }
    await _updateSyncStatus(id, 'synced');
    
    // Update the actual record's sync status
    if (_patientBox.containsKey(id)) {
      final patientData = _patientBox.get(id);
      if (patientData != null) {
        final patient = Map<String, dynamic>.from(patientData);
        patient['syncStatus'] = 'synced';
        await _patientBox.put(id, patient);
      }
    }
    
    if (_userBox.containsKey(id)) {
      final user = _userBox.get(id);
      if (user != null) {
        await _userBox.put(id, user.copyWith(syncStatus: 'synced'));
      }
    }
    
    if (_medicalRecordBox.containsKey(id)) {
      final record = _medicalRecordBox.get(id);
      if (record != null) {
        await _medicalRecordBox.put(id, record.copyWith(syncStatus: 'synced'));
      }
    }
    
    if (_vaccinationBox.containsKey(id)) {
      final vaccination = _vaccinationBox.get(id);
      if (vaccination != null) {
        await _vaccinationBox.put(id, vaccination.copyWith(syncStatus: 'synced'));
      }
    }
  }

  // Analytics
  static Future<Map<String, int>> getPatientStats() async {
    if (!_initialized) {
      await initialize();
    }
    final patientsData = _patientBox.values.toList();
    final patients = patientsData.map((data) => Map<String, dynamic>.from(data)).toList();
    return {
      'total': patients.length,
      'pregnant': patients.where((p) => p['isPregnant'] == true).length,
      'children': patients.where((p) => p['hasChildren'] == true).length,
      'male': patients.where((p) => (p['gender'] ?? '').toString().toLowerCase() == 'male').length,
      'female': patients.where((p) => (p['gender'] ?? '').toString().toLowerCase() == 'female').length,
    };
  }

  static Future<Map<String, int>> getVaccinationStats() async {
    final vaccinations = _vaccinationBox.values.toList();
    return {
      'total': vaccinations.length,
      'administered': vaccinations.where((v) => v.status == 'administered').length,
      'scheduled': vaccinations.where((v) => v.status == 'scheduled').length,
      'missed': vaccinations.where((v) => v.status == 'missed').length,
      'overdue': vaccinations.where((v) => v.status == 'scheduled' && v.dueDate.isBefore(DateTime.now())).length,
    };
  }

  // Get all medical records
  static Future<List<MedicalRecordModel>> getAllMedicalRecords() async {
    return _medicalRecordBox.values.toList();
  }

  // Get all vaccinations
  static Future<List<VaccinationModel>> getAllVaccinations() async {
    return _vaccinationBox.values.toList();
  }

  // Cleanup
  static Future<void> clearAllData() async {
    await _patientBox.clear();
    await _userBox.clear();
    await _medicalRecordBox.clear();
    await _vaccinationBox.clear();
    await _syncStatusBox.clear();
  }

  static Future<void> close() async {
    await _patientBox.close();
    await _userBox.close();
    await _medicalRecordBox.close();
    await _vaccinationBox.close();
    await _syncStatusBox.close();
  }
}
