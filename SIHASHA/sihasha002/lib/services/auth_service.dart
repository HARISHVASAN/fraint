import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import 'hive_store.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final Uuid _uuid = const Uuid();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<AuthResult> signInWithPhoneNumber(String phoneNumber) async {
    try {
      // Send OTP
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification completed
          await _signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          throw AuthException('Verification failed: ${e.message}');
        },
        codeSent: (String verificationId, int? resendToken) {
          // OTP sent successfully
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Auto-retrieval timeout
        },
      );

      return AuthResult.success('OTP sent successfully');
    } catch (e) {
      return AuthResult.error(e.toString());
    }
  }

  Future<AuthResult> verifyOTP(String verificationId, String otp) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );

      await _signInWithCredential(credential);
      return AuthResult.success('Login successful');
    } catch (e) {
      return AuthResult.error(e.toString());
    }
  }

  Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user;
    
    if (user != null) {
      // Check if user exists in Firestore
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      
      if (!userDoc.exists) {
        // Create new user with default role
        await _createNewUser(user);
      } else {
        // Update last login
        await _updateLastLogin(user.uid);
      }
    }
  }

  Future<void> _createNewUser(User firebaseUser) async {
    final newUser = User(
      id: firebaseUser.uid,
      phoneNumber: firebaseUser.phoneNumber ?? '',
      name: firebaseUser.displayName ?? 'User',
      role: UserRole.asha, // Default role
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      syncStatus: SyncStatus.pending,
    );

    // Save to Firestore
    await _firestore.collection('users').doc(firebaseUser.uid).set(newUser.toJson());
    
    // Save to local storage
    await HiveStore.saveUser(newUser);
  }

  Future<void> _updateLastLogin(String userId) async {
    final now = DateTime.now();
    
    // Update Firestore
    await _firestore.collection('users').doc(userId).update({
      'lastLoginAt': now,
      'updatedAt': now,
    });

    // Update local storage
    final user = HiveStore.getUser(userId);
    if (user != null) {
      final updatedUser = user.copyWith(
        lastLoginAt: now,
        updatedAt: now,
      );
      await HiveStore.saveUser(updatedUser);
    }
  }

  Future<void> updateUserProfile({
    String? name,
    String? email,
    String? photoUrl,
    String? phcId,
    String? village,
    String? ward,
    String? district,
    String? state,
  }) async {
    final user = currentUser;
    if (user == null) throw AuthException('User not authenticated');

    final updates = <String, dynamic>{
      'updatedAt': DateTime.now(),
    };

    if (name != null) updates['name'] = name;
    if (email != null) updates['email'] = email;
    if (photoUrl != null) updates['photoUrl'] = photoUrl;
    if (phcId != null) updates['phcId'] = phcId;
    if (village != null) updates['village'] = village;
    if (ward != null) updates['ward'] = ward;
    if (district != null) updates['district'] = district;
    if (state != null) updates['state'] = state;

    // Update Firestore
    await _firestore.collection('users').doc(user.uid).update(updates);

    // Update local storage
    final localUser = HiveStore.getUser(user.uid);
    if (localUser != null) {
      final updatedUser = localUser.copyWith(
        name: name ?? localUser.name,
        email: email ?? localUser.email,
        photoUrl: photoUrl ?? localUser.photoUrl,
        phcId: phcId ?? localUser.phcId,
        village: village ?? localUser.village,
        ward: ward ?? localUser.ward,
        district: district ?? localUser.district,
        state: state ?? localUser.state,
        updatedAt: DateTime.now(),
      );
      await HiveStore.saveUser(updatedUser);
    }
  }

  Future<void> updateUserRole(UserRole newRole) async {
    final user = currentUser;
    if (user == null) throw AuthException('User not authenticated');

    // Check if current user has admin privileges
    final currentUserData = HiveStore.getUser(user.uid);
    if (currentUserData?.role != UserRole.admin) {
      throw AuthException('Insufficient permissions to change user role');
    }

    final updates = {
      'role': newRole.name,
      'updatedAt': DateTime.now(),
    };

    // Update Firestore
    await _firestore.collection('users').doc(user.uid).update(updates);

    // Update local storage
    if (currentUserData != null) {
      final updatedUser = currentUserData.copyWith(
        role: newRole,
        updatedAt: DateTime.now(),
      );
      await HiveStore.saveUser(updatedUser);
    }
  }

  Future<User?> getCurrentUserData() async {
    final user = currentUser;
    if (user == null) return null;

    // Try to get from local storage first
    final localUser = HiveStore.getUser(user.uid);
    if (localUser != null) return localUser;

    // If not in local storage, fetch from Firestore
    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        final userData = User.fromJson(userDoc.data()!);
        await HiveStore.saveUser(userData);
        return userData;
      }
    } catch (e) {
      print('Error fetching user data: $e');
    }

    return null;
  }

  Future<List<User>> getUsersByRole(UserRole role) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: role.name)
          .get();

      final users = querySnapshot.docs
          .map((doc) => User.fromJson(doc.data()))
          .toList();

      // Save to local storage
      for (final user in users) {
        await HiveStore.saveUser(user);
      }

      return users;
    } catch (e) {
      print('Error fetching users by role: $e');
      return [];
    }
  }

  Future<List<User>> getAshaWorkersByVillage(String village) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: UserRole.asha.name)
          .where('village', isEqualTo: village)
          .get();

      final users = querySnapshot.docs
          .map((doc) => User.fromJson(doc.data()))
          .toList();

      // Save to local storage
      for (final user in users) {
        await HiveStore.saveUser(user);
      }

      return users;
    } catch (e) {
      print('Error fetching ASHA workers by village: $e');
      return [];
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<bool> isUserAdmin() async {
    final userData = await getCurrentUserData();
    return userData?.role == UserRole.admin;
  }

  Future<bool> isUserAsha() async {
    final userData = await getCurrentUserData();
    return userData?.role == UserRole.asha;
  }

  Future<bool> isUserPhc() async {
    final userData = await getCurrentUserData();
    return userData?.role == UserRole.phc;
  }

  Future<bool> hasPermission(String permission) async {
    final userData = await getCurrentUserData();
    if (userData == null) return false;

    switch (userData.role) {
      case UserRole.admin:
        return true; // Admin has all permissions
      case UserRole.phc:
        return _phcPermissions.contains(permission);
      case UserRole.asha:
        return _ashaPermissions.contains(permission);
    }
  }

  static const List<String> _ashaPermissions = [
    'create_patient',
    'update_patient',
    'view_patient',
    'create_encounter',
    'update_encounter',
    'view_encounter',
    'create_immunization',
    'update_immunization',
    'view_immunization',
    'create_reminder',
    'update_reminder',
    'view_reminder',
    'view_own_data',
  ];

  static const List<String> _phcPermissions = [
    ..._ashaPermissions,
    'view_all_patients',
    'view_all_encounters',
    'view_all_immunizations',
    'view_all_reminders',
    'export_data',
    'view_analytics',
    'manage_users',
  ];
}

class AuthResult {
  final bool isSuccess;
  final String message;
  final String? error;

  AuthResult.success(this.message)
      : isSuccess = true,
        error = null;

  AuthResult.error(this.error)
      : isSuccess = false,
        message = '';

  @override
  String toString() {
    return isSuccess ? message : error ?? 'Unknown error';
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => 'AuthException: $message';
}
