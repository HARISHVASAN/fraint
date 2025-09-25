import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
  );

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  @override
  Future<void> sendOtp(String phoneNumber) async {
    try {
      await _remoteDataSource.sendOtp(phoneNumber);
    } catch (e) {
      throw AuthFailure(message: e.toString());
    }
  }

  @override
  Future<User> verifyOtp(String phoneNumber, String otp) async {
    try {
      final userModel = await _remoteDataSource.verifyOtp(phoneNumber, otp);
      await _localDataSource.saveUser(userModel);
      return userModel.toEntity();
    } catch (e) {
      throw AuthFailure(message: e.toString());
    }
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      // First try to get from local storage
      final localUser = await _localDataSource.getUser();
      if (localUser != null) {
        return localUser.toEntity();
      }

      // If not found locally, try remote
      final remoteUser = await _remoteDataSource.getCurrentUser();
      if (remoteUser != null) {
        await _localDataSource.saveUser(remoteUser);
        return remoteUser.toEntity();
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _remoteDataSource.signOut();
      await _localDataSource.clearUser();
      await _localDataSource.clearTokens();
    } catch (e) {
      throw AuthFailure(message: e.toString());
    }
  }

  @override
  Future<void> refreshToken() async {
    try {
      await _remoteDataSource.refreshToken();
    } catch (e) {
      throw AuthFailure(message: e.toString());
    }
  }

  @override
  Future<User> updateProfile(User user) async {
    try {
      final userModel = await _remoteDataSource.updateProfile(
        UserModel.fromEntity(user),
      );
      await _localDataSource.saveUser(userModel);
      return userModel.toEntity();
    } catch (e) {
      throw AuthFailure(message: e.toString());
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      await _remoteDataSource.deleteAccount();
      await _localDataSource.clearUser();
      await _localDataSource.clearTokens();
    } catch (e) {
      throw AuthFailure(message: e.toString());
    }
  }

  @override
  Stream<User?> get authStateChanges => _remoteDataSource.authStateChanges.map(
        (user) => user != null ? UserModel.fromJson(user.toJson()).toEntity() : null,
      );
}
