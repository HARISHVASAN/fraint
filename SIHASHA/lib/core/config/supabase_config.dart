class SupabaseConfig {
  // Your Supabase project configuration
  static const String supabaseUrl = 'https://kelaodjuqloacgrrbdea.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_IQt4GzAKYCJmUzo_YCpMpQ_6i-yQpd7'; // Supabase publishable key
  
  // Database table names
  static const String patientsTable = 'patients';
  static const String usersTable = 'users';
  static const String syncLogTable = 'sync_log';
  
  // Auth roles
  static const String ashaWorkerRole = 'asha_worker';
  static const String phcStaffRole = 'phc_staff';
  static const String adminRole = 'admin';
}
