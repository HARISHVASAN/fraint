import '../entities/user.dart';

abstract class AuthRepository {
  // Phone Authentication
  Future<void> sendOtp(String phoneNumber);
  Future<User> verifyOtp(String phoneNumber, String otp);
  
  // Session Management
  Future<User?> getCurrentUser();
  Future<void> signOut();
  Future<void> refreshToken();
  
  // Profile Management
  Future<User> updateProfile(User user);
  Future<void> deleteAccount();
  
  // Stream for auth state changes
  Stream<User?> get authStateChanges;
}

