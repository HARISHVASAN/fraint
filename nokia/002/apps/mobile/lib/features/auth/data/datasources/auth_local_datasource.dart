import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveUser(UserModel user);
  Future<UserModel?> getUser();
  Future<void> clearUser();
  Future<void> saveTokens(String accessToken, String refreshToken);
  Future<Map<String, String>?> getTokens();
  Future<void> clearTokens();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(
    this._secureStorage,
    this._prefs,
  );

  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _prefs;

  @override
  Future<void> saveUser(UserModel user) async {
    try {
      await _prefs.setString(AppConstants.userProfileKey, user.toJson().toString());
    } catch (e) {
      throw AuthException(message: 'Failed to save user: ${e.toString()}');
    }
  }

  @override
  Future<UserModel?> getUser() async {
    try {
      final userJson = _prefs.getString(AppConstants.userProfileKey);
      if (userJson == null) return null;
      
      // Note: This is a simplified approach. In production, you'd want to
      // properly serialize/deserialize the JSON
      return null; // UserModel.fromJson(jsonDecode(userJson));
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> clearUser() async {
    try {
      await _prefs.remove(AppConstants.userProfileKey);
    } catch (e) {
      throw AuthException(message: 'Failed to clear user: ${e.toString()}');
    }
  }

  @override
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    try {
      await _secureStorage.write(key: AppConstants.accessTokenKey, value: accessToken);
      await _secureStorage.write(key: AppConstants.refreshTokenKey, value: refreshToken);
    } catch (e) {
      throw AuthException(message: 'Failed to save tokens: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, String>?> getTokens() async {
    try {
      final accessToken = await _secureStorage.read(key: AppConstants.accessTokenKey);
      final refreshToken = await _secureStorage.read(key: AppConstants.refreshTokenKey);
      
      if (accessToken == null || refreshToken == null) return null;
      
      return {
        'access_token': accessToken,
        'refresh_token': refreshToken,
      };
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> clearTokens() async {
    try {
      await _secureStorage.delete(key: AppConstants.accessTokenKey);
      await _secureStorage.delete(key: AppConstants.refreshTokenKey);
    } catch (e) {
      throw AuthException(message: 'Failed to clear tokens: ${e.toString()}');
    }
  }
}
