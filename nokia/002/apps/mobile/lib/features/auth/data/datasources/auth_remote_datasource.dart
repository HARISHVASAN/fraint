import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<void> sendOtp(String phoneNumber);
  Future<UserModel> verifyOtp(String phoneNumber, String otp);
  Future<UserModel?> getCurrentUser();
  Future<void> signOut();
  Future<void> refreshToken();
  Future<UserModel> updateProfile(UserModel user);
  Future<void> deleteAccount();
  Stream<User?> get authStateChanges;
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._supabaseClient);

  final SupabaseClient _supabaseClient;

  @override
  Future<void> sendOtp(String phoneNumber) async {
    try {
      await _supabaseClient.auth.signInWithOtp(
        phone: phoneNumber,
        options: const AuthOptions(
          redirectTo: 'miles2smiles://auth/callback',
        ),
      );
    } catch (e) {
      throw AuthException(message: 'Failed to send OTP: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> verifyOtp(String phoneNumber, String otp) async {
    try {
      final response = await _supabaseClient.auth.verifyOTP(
        type: OtpType.sms,
        token: otp,
        phone: phoneNumber,
      );

      if (response.user == null) {
        throw OtpVerificationException();
      }

      // Get or create user profile
      final userModel = await _getOrCreateUserProfile(response.user!);
      return userModel;
    } catch (e) {
      if (e is AuthException) rethrow;
      throw OtpVerificationException(message: 'OTP verification failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _supabaseClient.auth.currentUser;
      if (user == null) return null;

      final profile = await _supabaseClient
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();

      return UserModel.fromJson(profile);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _supabaseClient.auth.signOut();
    } catch (e) {
      throw AuthException(message: 'Failed to sign out: ${e.toString()}');
    }
  }

  @override
  Future<void> refreshToken() async {
    try {
      await _supabaseClient.auth.refreshSession();
    } catch (e) {
      throw AuthException(message: 'Failed to refresh token: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> updateProfile(UserModel user) async {
    try {
      final response = await _supabaseClient
          .from('profiles')
          .update(user.toJson())
          .eq('id', user.id)
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      throw AuthException(message: 'Failed to update profile: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      final user = _supabaseClient.auth.currentUser;
      if (user == null) throw AuthException(message: 'No user logged in');

      await _supabaseClient.from('profiles').delete().eq('id', user.id);
      await _supabaseClient.auth.admin.deleteUser(user.id);
    } catch (e) {
      throw AuthException(message: 'Failed to delete account: ${e.toString()}');
    }
  }

  @override
  Stream<User?> get authStateChanges => _supabaseClient.auth.onAuthStateChange.map(
        (data) => data.session?.user,
      );

  Future<UserModel> _getOrCreateUserProfile(User user) async {
    try {
      // Try to get existing profile
      final existingProfile = await _supabaseClient
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (existingProfile != null) {
        return UserModel.fromJson(existingProfile);
      }

      // Create new profile
      final newProfile = UserModel(
        id: user.id,
        phoneNumber: user.phone ?? '',
        fullName: user.userMetadata?['full_name'] ?? '',
        email: user.email ?? '',
        profileImageUrl: user.userMetadata?['avatar_url'],
        createdAt: DateTime.parse(user.createdAt),
        updatedAt: DateTime.now(),
        isVerified: user.emailConfirmedAt != null,
        isDriver: false,
        rating: null,
        totalRides: 0,
      );

      await _supabaseClient.from('profiles').insert(newProfile.toJson());
      return newProfile;
    } catch (e) {
      throw AuthException(message: 'Failed to get/create user profile: ${e.toString()}');
    }
  }
}
