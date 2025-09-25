class AppConstants {
  // App Info
  static const String appName = 'Miles2Smiles';
  static const String appVersion = '1.0.0';
  
  // API Configuration
  static const String baseUrl = String.fromEnvironment('BASE_URL', defaultValue: 'https://api.miles2smiles.com');
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
  
  // Google Maps
  static const String googleMapsApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY', defaultValue: '');
  
  // Razorpay
  static const String razorpayKeyId = String.fromEnvironment('RAZORPAY_KEY_ID', defaultValue: '');
  
  // Firebase
  static const String firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID', defaultValue: '');
  
  // Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userProfileKey = 'user_profile';
  static const String fcmTokenKey = 'fcm_token';
  
  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);
  
  // Map Configuration
  static const double defaultZoom = 15.0;
  static const double maxZoom = 20.0;
  static const double minZoom = 5.0;
  
  // Ride Configuration
  static const double maxSearchRadiusKm = 50.0;
  static const int maxSeatsPerRide = 6;
  static const Duration rideRequestTimeout = Duration(minutes: 5);
  
  // Payment Configuration
  static const String defaultCurrency = 'INR';
  static const double minPaymentAmount = 1.0;
  static const double maxPaymentAmount = 10000.0;
}

