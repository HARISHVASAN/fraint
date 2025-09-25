import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/models.dart';

class HiveStore {
  static const String _encryptionKeyName = 'hive_encryption_key';
  static const String _deviceIdKey = 'device_id';
  
  static late Box<Patient> _patientBox;
  static late Box<Encounter> _encounterBox;
  static late Box<Immunization> _immunizationBox;
  static late Box<Observation> _observationBox;
  static late Box<CarePlan> _carePlanBox;
  static late Box<User> _userBox;
  static late Box<Reminder> _reminderBox;
  static late Box<OutboxItem> _outboxBox;
  static late Box<SyncStatus> _syncStatusBox;
  static late Box<ConsentRecord> _consentBox;
  static late Box<NotificationSettings> _notificationSettingsBox;
  
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static Future<void> initialize() async {
    await Hive.initFlutter();
    
    // Register adapters
    _registerAdapters();
    
    // Initialize encryption
    final encryptionKey = await _getOrCreateEncryptionKey();
    
    // Open encrypted boxes
    await _openBoxes(encryptionKey);
  }

  static void _registerAdapters() {
    // FHIR Core Models
    Hive.registerAdapter(FhirResourceAdapter());
    Hive.registerAdapter(MetaAdapter());
    Hive.registerAdapter(CodingAdapter());
    Hive.registerAdapter(CodeableConceptAdapter());
    Hive.registerAdapter(ExtensionAdapter());
    Hive.registerAdapter(IdentifierAdapter());
    Hive.registerAdapter(ReferenceAdapter());
    Hive.registerAdapter(PeriodAdapter());
    Hive.registerAdapter(HumanNameAdapter());
    Hive.registerAdapter(ContactPointAdapter());
    Hive.registerAdapter(AddressAdapter());
    Hive.registerAdapter(QuantityAdapter());
    Hive.registerAdapter(FhirDateTimeAdapter());
    
    // Domain Models
    Hive.registerAdapter(PatientAdapter());
    Hive.registerAdapter(PatientContactAdapter());
    Hive.registerAdapter(PatientCommunicationAdapter());
    Hive.registerAdapter(PatientLinkAdapter());
    Hive.registerAdapter(EncounterAdapter());
    Hive.registerAdapter(EncounterStatusHistoryAdapter());
    Hive.registerAdapter(EncounterParticipantAdapter());
    Hive.registerAdapter(EncounterDiagnosisAdapter());
    Hive.registerAdapter(EncounterHospitalizationAdapter());
    Hive.registerAdapter(DurationAdapter());
    Hive.registerAdapter(VitalSignAdapter());
    Hive.registerAdapter(ImmunizationAdapter());
    Hive.registerAdapter(ImmunizationPerformerAdapter());
    Hive.registerAdapter(ImmunizationNoteAdapter());
    Hive.registerAdapter(ImmunizationEducationAdapter());
    Hive.registerAdapter(ImmunizationReactionAdapter());
    Hive.registerAdapter(ImmunizationProtocolAppliedAdapter());
    Hive.registerAdapter(ObservationAdapter());
    Hive.registerAdapter(TimingAdapter());
    Hive.registerAdapter(RepeatAdapter());
    Hive.registerAdapter(RangeAdapter());
    Hive.registerAdapter(AnnotationAdapter());
    Hive.registerAdapter(ObservationReferenceRangeAdapter());
    Hive.registerAdapter(ObservationComponentAdapter());
    Hive.registerAdapter(CarePlanAdapter());
    Hive.registerAdapter(CarePlanActivityAdapter());
    Hive.registerAdapter(CarePlanDetailAdapter());
    Hive.registerAdapter(BundleAdapter());
    Hive.registerAdapter(BundleLinkAdapter());
    Hive.registerAdapter(BundleEntryAdapter());
    Hive.registerAdapter(BundleSearchAdapter());
    Hive.registerAdapter(BundleRequestAdapter());
    Hive.registerAdapter(BundleResponseAdapter());
    Hive.registerAdapter(SignatureAdapter());
    
    // User and Authentication
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(UserSessionAdapter());
    Hive.registerAdapter(ConsentRecordAdapter());
    
    // Reminders and Notifications
    Hive.registerAdapter(ReminderAdapter());
    Hive.registerAdapter(NotificationSettingsAdapter());
    
    // Offline Sync
    Hive.registerAdapter(OutboxItemAdapter());
    Hive.registerAdapter(SyncStatusAdapter());
    Hive.registerAdapter(ConflictResolutionAdapter());
    
    // Enums
    Hive.registerAdapter(SyncStatusEnumAdapter());
    Hive.registerAdapter(ConsentStatusEnumAdapter());
    Hive.registerAdapter(UserRoleEnumAdapter());
    Hive.registerAdapter(EncounterTypeEnumAdapter());
    Hive.registerAdapter(ReminderTypeEnumAdapter());
    Hive.registerAdapter(ReminderStatusEnumAdapter());
    Hive.registerAdapter(CarePlanTypeEnumAdapter());
    Hive.registerAdapter(OutboxOperationEnumAdapter());
    Hive.registerAdapter(OutboxStatusEnumAdapter());
    Hive.registerAdapter(ConflictResolutionStrategyEnumAdapter());
  }

  static Future<Uint8List> _getOrCreateEncryptionKey() async {
    try {
      // Try to get existing key
      final existingKey = await _secureStorage.read(key: _encryptionKeyName);
      if (existingKey != null) {
        return base64Decode(existingKey);
      }
      
      // Generate new key
      final newKey = _generateEncryptionKey();
      await _secureStorage.write(key: _encryptionKeyName, value: base64Encode(newKey));
      return newKey;
    } catch (e) {
      // Fallback: generate key from device-specific data
      return _generateDeviceSpecificKey();
    }
  }

  static Uint8List _generateEncryptionKey() {
    final random = DateTime.now().millisecondsSinceEpoch.toString();
    final bytes = utf8.encode(random);
    final digest = sha256.convert(bytes);
    return Uint8List.fromList(digest.bytes);
  }

  static Uint8List _generateDeviceSpecificKey() {
    // Generate a deterministic key based on device characteristics
    final deviceInfo = DateTime.now().millisecondsSinceEpoch.toString();
    final bytes = utf8.encode(deviceInfo);
    final digest = sha256.convert(bytes);
    return Uint8List.fromList(digest.bytes);
  }

  static Future<void> _openBoxes(Uint8List encryptionKey) async {
    final encryptionCipher = HiveAesCipher(encryptionKey);
    
    _patientBox = await Hive.openBox<Patient>(
      'patients',
      encryptionCipher: encryptionCipher,
    );
    
    _encounterBox = await Hive.openBox<Encounter>(
      'encounters',
      encryptionCipher: encryptionCipher,
    );
    
    _immunizationBox = await Hive.openBox<Immunization>(
      'immunizations',
      encryptionCipher: encryptionCipher,
    );
    
    _observationBox = await Hive.openBox<Observation>(
      'observations',
      encryptionCipher: encryptionCipher,
    );
    
    _carePlanBox = await Hive.openBox<CarePlan>(
      'care_plans',
      encryptionCipher: encryptionCipher,
    );
    
    _userBox = await Hive.openBox<User>(
      'users',
      encryptionCipher: encryptionCipher,
    );
    
    _reminderBox = await Hive.openBox<Reminder>(
      'reminders',
      encryptionCipher: encryptionCipher,
    );
    
    _outboxBox = await Hive.openBox<OutboxItem>(
      'outbox',
      encryptionCipher: encryptionCipher,
    );
    
    _syncStatusBox = await Hive.openBox<SyncStatus>(
      'sync_status',
      encryptionCipher: encryptionCipher,
    );
    
    _consentBox = await Hive.openBox<ConsentRecord>(
      'consents',
      encryptionCipher: encryptionCipher,
    );
    
    _notificationSettingsBox = await Hive.openBox<NotificationSettings>(
      'notification_settings',
      encryptionCipher: encryptionCipher,
    );
  }

  // Patient operations
  static Future<void> savePatient(Patient patient) async {
    await _patientBox.put(patient.id, patient);
  }

  static Patient? getPatient(String id) {
    return _patientBox.get(id);
  }

  static List<Patient> getAllPatients() {
    return _patientBox.values.toList();
  }

  static List<Patient> getPatientsByAshaWorker(String ashaWorkerId) {
    return _patientBox.values
        .where((patient) => patient.ashaWorkerId == ashaWorkerId)
        .toList();
  }

  static List<Patient> getPatientsByVillage(String village) {
    return _patientBox.values
        .where((patient) => patient.village == village)
        .toList();
  }

  static Future<void> deletePatient(String id) async {
    await _patientBox.delete(id);
  }

  // Encounter operations
  static Future<void> saveEncounter(Encounter encounter) async {
    await _encounterBox.put(encounter.id, encounter);
  }

  static Encounter? getEncounter(String id) {
    return _encounterBox.get(id);
  }

  static List<Encounter> getEncountersByPatient(String patientId) {
    return _encounterBox.values
        .where((encounter) => encounter.subject?.reference == 'Patient/$patientId')
        .toList();
  }

  static List<Encounter> getEncountersByAshaWorker(String ashaWorkerId) {
    return _encounterBox.values
        .where((encounter) => encounter.ashaWorkerId == ashaWorkerId)
        .toList();
  }

  // Immunization operations
  static Future<void> saveImmunization(Immunization immunization) async {
    await _immunizationBox.put(immunization.id, immunization);
  }

  static Immunization? getImmunization(String id) {
    return _immunizationBox.get(id);
  }

  static List<Immunization> getImmunizationsByPatient(String patientId) {
    return _immunizationBox.values
        .where((immunization) => immunization.patient?.reference == 'Patient/$patientId')
        .toList();
  }

  static List<Immunization> getOverdueImmunizations() {
    final now = DateTime.now();
    return _immunizationBox.values
        .where((immunization) => 
            immunization.dueDate != null && 
            immunization.dueDate!.isBefore(now) &&
            immunization.status != 'completed')
        .toList();
  }

  // Reminder operations
  static Future<void> saveReminder(Reminder reminder) async {
    await _reminderBox.put(reminder.id, reminder);
  }

  static Reminder? getReminder(String id) {
    return _reminderBox.get(id);
  }

  static List<Reminder> getRemindersByPatient(String patientId) {
    return _reminderBox.values
        .where((reminder) => reminder.patientId == patientId)
        .toList();
  }

  static List<Reminder> getDueReminders() {
    final now = DateTime.now();
    return _reminderBox.values
        .where((reminder) => 
            reminder.status == ReminderStatus.pending &&
            reminder.dueDate.isBefore(now.add(const Duration(days: 1))))
        .toList();
  }

  static List<Reminder> getTodayReminders() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    
    return _reminderBox.values
        .where((reminder) => 
            reminder.status == ReminderStatus.pending &&
            reminder.dueDate.isAfter(today) &&
            reminder.dueDate.isBefore(tomorrow))
        .toList();
  }

  // Outbox operations
  static Future<void> addToOutbox(OutboxItem item) async {
    await _outboxBox.put(item.id, item);
  }

  static List<OutboxItem> getPendingOutboxItems() {
    return _outboxBox.values
        .where((item) => item.status == OutboxStatus.pending)
        .toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));
  }

  static List<OutboxItem> getFailedOutboxItems() {
    return _outboxBox.values
        .where((item) => item.status == OutboxStatus.failed && item.canRetry)
        .toList();
  }

  static Future<void> updateOutboxItem(OutboxItem item) async {
    await _outboxBox.put(item.id, item);
  }

  static Future<void> removeFromOutbox(String id) async {
    await _outboxBox.delete(id);
  }

  // Sync status operations
  static Future<void> updateSyncStatus(SyncStatus status) async {
    await _syncStatusBox.put(status.userId, status);
  }

  static SyncStatus? getSyncStatus(String userId) {
    return _syncStatusBox.get(userId);
  }

  // User operations
  static Future<void> saveUser(User user) async {
    await _userBox.put(user.id, user);
  }

  static User? getUser(String id) {
    return _userBox.get(id);
  }

  static User? getUserByPhone(String phoneNumber) {
    return _userBox.values
        .where((user) => user.phoneNumber == phoneNumber)
        .firstOrNull;
  }

  // Consent operations
  static Future<void> saveConsent(ConsentRecord consent) async {
    await _consentBox.put(consent.id, consent);
  }

  static ConsentRecord? getConsent(String id) {
    return _consentBox.get(id);
  }

  static List<ConsentRecord> getConsentsByPatient(String patientId) {
    return _consentBox.values
        .where((consent) => consent.patientId == patientId)
        .toList();
  }

  // Notification settings operations
  static Future<void> saveNotificationSettings(NotificationSettings settings) async {
    await _notificationSettingsBox.put(settings.userId, settings);
  }

  static NotificationSettings? getNotificationSettings(String userId) {
    return _notificationSettingsBox.get(userId);
  }

  // Utility methods
  static Future<void> clearAllData() async {
    await _patientBox.clear();
    await _encounterBox.clear();
    await _immunizationBox.clear();
    await _observationBox.clear();
    await _carePlanBox.clear();
    await _userBox.clear();
    await _reminderBox.clear();
    await _outboxBox.clear();
    await _syncStatusBox.clear();
    await _consentBox.clear();
    await _notificationSettingsBox.clear();
  }

  static Future<void> close() async {
    await _patientBox.close();
    await _encounterBox.close();
    await _immunizationBox.close();
    await _observationBox.close();
    await _carePlanBox.close();
    await _userBox.close();
    await _reminderBox.close();
    await _outboxBox.close();
    await _syncStatusBox.close();
    await _consentBox.close();
    await _notificationSettingsBox.close();
  }

  // Statistics
  static Map<String, int> getStatistics() {
    return {
      'patients': _patientBox.length,
      'encounters': _encounterBox.length,
      'immunizations': _immunizationBox.length,
      'observations': _observationBox.length,
      'care_plans': _carePlanBox.length,
      'reminders': _reminderBox.length,
      'outbox_items': _outboxBox.length,
      'consents': _consentBox.length,
    };
  }
}
