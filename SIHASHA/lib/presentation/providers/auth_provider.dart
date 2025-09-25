import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../data/models/user_model.dart';
import '../../core/constants/app_constants.dart';
import '../services/auth/firebase_auth_service.dart';
import '../services/database/hive_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isAuthenticated = false;

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;
  bool get isASHAWorker => _currentUser?.isASHAWorker ?? false;
  bool get isPHCStaff => _currentUser?.isPHCStaff ?? false;

  // Initialize auth state
  Future<void> initialize() async {
    _setLoading(true);
    try {
      final user = await FirebaseAuthService.getCurrentUserData();
      if (user != null) {
        _currentUser = user;
        _isAuthenticated = true;
      }
    } catch (e) {
      _setError('Failed to initialize auth: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Phone number verification
  Future<void> verifyPhoneNumber(String phoneNumber) async {
    _setLoading(true);
    _clearError();
    
    try {
      await FirebaseAuthService.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        onCodeSent: (verificationId) {
          // Store verification ID for OTP verification
          _verificationId = verificationId;
        },
        onError: (message) {
          _setError(message);
        },
        onCompleted: () {
          _setLoading(false);
        },
      );
    } catch (e) {
      _setError('Phone verification failed: $e');
      _setLoading(false);
    }
  }

  // Verify OTP
  Future<bool> verifyOTP(String otp) async {
    _setLoading(true);
    _clearError();
    
    try {
      final user = await FirebaseAuthService.verifyOTP(
        verificationId: _verificationId!,
        otp: otp,
      );
      
      if (user != null) {
        _currentUser = user;
        _isAuthenticated = true;
        _setLoading(false);
        return true;
      } else {
        // New user needs to complete registration
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('OTP verification failed: $e');
      _setLoading(false);
      return false;
    }
  }

  // Complete registration
  Future<bool> completeRegistration({
    required String name,
    required String role,
    required String designation,
    required String phcId,
    required String phcName,
    required String district,
    required String state,
    required String village,
    String email = '',
    List<String> assignedVillages = const [],
    String supervisorId = '',
    String supervisorName = '',
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      final user = await FirebaseAuthService.completeRegistration(
        name: name,
        role: role,
        designation: designation,
        phcId: phcId,
        phcName: phcName,
        district: district,
        state: state,
        village: village,
        email: email,
        assignedVillages: assignedVillages,
        supervisorId: supervisorId,
        supervisorName: supervisorName,
      );
      
      _currentUser = user;
      _isAuthenticated = true;
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Registration failed: $e');
      _setLoading(false);
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await FirebaseAuthService.signOut();
      _currentUser = null;
      _isAuthenticated = false;
      _verificationId = null;
    } catch (e) {
      _setError('Sign out failed: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Update user profile
  Future<bool> updateProfile(UserModel updatedUser) async {
    _setLoading(true);
    _clearError();
    
    try {
      await FirebaseAuthService.updateUserProfile(updatedUser);
      _currentUser = updatedUser;
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Profile update failed: $e');
      _setLoading(false);
      return false;
    }
  }

  // Check if user exists
  Future<bool> userExists(String phoneNumber) async {
    try {
      return await FirebaseAuthService.userExists(phoneNumber);
    } catch (e) {
      _setError('Failed to check user existence: $e');
      return false;
    }
  }

  // Refresh user data
  Future<void> refreshUserData() async {
    try {
      final user = await FirebaseAuthService.getCurrentUserData();
      if (user != null) {
        _currentUser = user;
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to refresh user data: $e');
    }
  }

  // Check permissions
  bool hasPermission(String permission) {
    return _currentUser?.hasPermission(permission) ?? false;
  }

  // Check if user can perform action
  bool canAddPatient() => hasPermission('canAddPatient');
  bool canEditPatient() => hasPermission('canEditPatient');
  bool canViewPatient() => hasPermission('canViewPatient');
  bool canAddMedicalRecord() => hasPermission('canAddMedicalRecord');
  bool canEditMedicalRecord() => hasPermission('canEditMedicalRecord');
  bool canViewMedicalRecord() => hasPermission('canViewMedicalRecord');
  bool canAddVaccination() => hasPermission('canAddVaccination');
  bool canEditVaccination() => hasPermission('canEditVaccination');
  bool canViewVaccination() => hasPermission('canViewVaccination');
  bool canViewReports() => hasPermission('canViewReports');
  bool canExportData() => hasPermission('canExportData');
  bool canManageUsers() => hasPermission('canManageUsers');
  bool canViewAnalytics() => hasPermission('canViewAnalytics');

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String? _verificationId;
}


