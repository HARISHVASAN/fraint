import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/user_model.dart';
import '../database/hive_service.dart';

class FirebaseAuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  static User? get currentUser => _auth.currentUser;
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Phone number verification
  static Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String message) onError,
    required Function() onCompleted,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
          onCompleted();
        },
        verificationFailed: (FirebaseAuthException e) {
          onError(e.message ?? 'Verification failed');
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Auto-retrieval timeout
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      onError('Phone verification failed: $e');
    }
  }

  // Verify OTP
  static Future<UserModel?> verifyOTP({
    required String verificationId,
    required String otp,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      
      if (userCredential.user != null) {
        // Get user data from Firestore
        final userDoc = await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();

        if (userDoc.exists) {
          final userData = userDoc.data()!;
          final userModel = UserModel.fromJson({
            'id': userCredential.user!.uid,
            ...userData,
          });

          // Save user to local database
          await HiveService.saveUser(userModel);
          
          return userModel;
        } else {
          // New user - need to complete registration
          return null;
        }
      }
      
      return null;
    } catch (e) {
      throw Exception('OTP verification failed: $e');
    }
  }

  // Complete user registration
  static Future<UserModel> completeRegistration({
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
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user');
      }

      final userModel = UserModel(
        id: user.uid,
        name: name,
        phoneNumber: user.phoneNumber ?? '',
        email: email,
        role: role,
        designation: designation,
        phcId: phcId,
        phcName: phcName,
        district: district,
        state: state,
        village: village,
        registrationDate: DateTime.now(),
        lastLogin: DateTime.now(),
        assignedVillages: assignedVillages,
        supervisorId: supervisorId,
        supervisorName: supervisorName,
        permissions: _getDefaultPermissions(role),
      );

      // Save to Firestore
      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(userModel.toJson());

      // Save to local database
      await HiveService.saveUser(userModel);

      return userModel;
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  // Get current user data
  static Future<UserModel?> getCurrentUserData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      // Try to get from local database first
      final localUser = await HiveService.getUser(user.uid);
      if (localUser != null) {
        return localUser;
      }

      // If not in local database, get from Firestore
      final userDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        final userData = userDoc.data()!;
        final userModel = UserModel.fromJson({
          'id': user.uid,
          ...userData,
        });

        // Save to local database
        await HiveService.saveUser(userModel);
        
        return userModel;
      }

      return null;
    } catch (e) {
      throw Exception('Failed to get user data: $e');
    }
  }

  // Update user profile
  static Future<void> updateUserProfile(UserModel updatedUser) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user');
      }

      // Update Firestore
      await _firestore
          .collection('users')
          .doc(user.uid)
          .update(updatedUser.toJson());

      // Update local database
      await HiveService.saveUser(updatedUser);
    } catch (e) {
      throw Exception('Profile update failed: $e');
    }
  }

  // Check if user exists
  static Future<bool> userExists(String phoneNumber) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('phoneNumber', isEqualTo: phoneNumber)
          .limit(1)
          .get();

      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Get default permissions based on role
  static Map<String, dynamic> _getDefaultPermissions(String role) {
    switch (role) {
      case AppConstants.ashaWorkerRole:
        return {
          'canAddPatient': true,
          'canEditPatient': true,
          'canViewPatient': true,
          'canAddMedicalRecord': true,
          'canEditMedicalRecord': true,
          'canViewMedicalRecord': true,
          'canAddVaccination': true,
          'canEditVaccination': true,
          'canViewVaccination': true,
          'canViewReports': false,
          'canExportData': false,
          'canManageUsers': false,
          'canViewAnalytics': false,
        };
      case AppConstants.phcStaffRole:
        return {
          'canAddPatient': true,
          'canEditPatient': true,
          'canViewPatient': true,
          'canAddMedicalRecord': true,
          'canEditMedicalRecord': true,
          'canViewMedicalRecord': true,
          'canAddVaccination': true,
          'canEditVaccination': true,
          'canViewVaccination': true,
          'canViewReports': true,
          'canExportData': true,
          'canManageUsers': true,
          'canViewAnalytics': true,
        };
      default:
        return {};
    }
  }

  // Check internet connectivity
  static Future<bool> isConnected() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Resend OTP
  static Future<void> resendOTP(String phoneNumber) async {
    try {
      await verifyPhoneNumber(
        phoneNumber: phoneNumber,
        onCodeSent: (verificationId) {
          // Handle code sent
        },
        onError: (message) {
          throw Exception(message);
        },
        onCompleted: () {
          // Handle completion
        },
      );
    } catch (e) {
      throw Exception('Failed to resend OTP: $e');
    }
  }

  // Delete user account
  static Future<void> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user');
      }

      // Delete from Firestore
      await _firestore
          .collection('users')
          .doc(user.uid)
          .delete();

      // Delete from local database
      await HiveService.deletePatient(user.uid);

      // Delete Firebase Auth account
      await user.delete();
    } catch (e) {
      throw Exception('Account deletion failed: $e');
    }
  }
}


