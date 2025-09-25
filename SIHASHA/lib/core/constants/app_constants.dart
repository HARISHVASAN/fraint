class AppConstants {
  // App Information
  static const String appName = 'SIHASHA Healthcare';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Empowering Rural Health';
  
  // Database Box Names
  static const String patientBoxName = 'patients';
  static const String userBoxName = 'users';
  static const String medicalRecordBoxName = 'medical_records';
  static const String vaccinationBoxName = 'vaccinations';
  static const String syncStatusBoxName = 'sync_status';
  
  // Firebase Collections
  static const String patientsCollection = 'patients';
  static const String usersCollection = 'users';
  static const String medicalRecordsCollection = 'medical_records';
  static const String vaccinationsCollection = 'vaccinations';
  static const String syncStatusCollection = 'sync_status';
  
  // User Roles
  static const String ashaWorkerRole = 'asha_worker';
  static const String phcStaffRole = 'phc_staff';
  static const String adminRole = 'admin';
  
  // Sync Status
  static const String syncPending = 'pending';
  static const String syncInProgress = 'in_progress';
  static const String syncCompleted = 'completed';
  static const String syncFailed = 'failed';
  
  // Vaccination Status
  static const String vaccinationScheduled = 'scheduled';
  static const String vaccinationAdministered = 'administered';
  static const String vaccinationMissed = 'missed';
  static const String vaccinationOverdue = 'overdue';
  
  // Notification Types
  static const String notificationVaccinationReminder = 'vaccination_reminder';
  static const String notificationCheckupReminder = 'checkup_reminder';
  static const String notificationEmergency = 'emergency';
  static const String notificationSync = 'sync';
  
  // File Extensions
  static const String csvExtension = '.csv';
  static const String pdfExtension = '.pdf';
  static const String jsonExtension = '.json';
  
  // Date Formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String timeFormat = 'HH:mm';
  
  // Validation
  static const int minPhoneLength = 10;
  static const int maxPhoneLength = 15;
  static const int minAge = 0;
  static const int maxAge = 120;
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 20;
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Cache
  static const int cacheExpirationDays = 7;
  static const int maxCacheSize = 100 * 1024 * 1024; // 100MB
  
  // Network
  static const int connectionTimeoutSeconds = 30;
  static const int receiveTimeoutSeconds = 30;
  static const int sendTimeoutSeconds = 30;
  
  // Encryption
  static const String encryptionKey = 'sihasha_healthcare_key_2024';
  
  // Emergency
  static const String emergencyContactNumber = '+91-100';
  static const String emergencySmsTemplate = 'EMERGENCY: Patient {patientName} needs immediate medical attention at {location}.';
  
  // Default Values
  static const String defaultCountryCode = '+91';
  static const String defaultLanguage = 'en';
  static const String defaultTheme = 'system';
  
  // API Endpoints (if using custom backend)
  static const String baseUrl = 'https://api.sihasha.com';
  static const String authEndpoint = '/auth';
  static const String patientsEndpoint = '/patients';
  static const String medicalRecordsEndpoint = '/medical-records';
  static const String vaccinationsEndpoint = '/vaccinations';
  static const String syncEndpoint = '/sync';
  static const String exportEndpoint = '/export';
}