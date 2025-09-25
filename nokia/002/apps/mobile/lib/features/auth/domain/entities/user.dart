import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

@freezed
class User with _$User {
  const factory User({
    required String id,
    required String phoneNumber,
    required String fullName,
    required String email,
    String? profileImageUrl,
    required DateTime createdAt,
    required DateTime updatedAt,
    required bool isVerified,
    required bool isDriver,
    String? vehicleId,
    double? rating,
    int? totalRides,
  }) = _User;

  const User._();

  String get displayName => fullName.isNotEmpty ? fullName : phoneNumber;
  
  bool get hasProfileImage => profileImageUrl != null && profileImageUrl!.isNotEmpty;
  
  String get initials {
    if (fullName.isNotEmpty) {
      final names = fullName.split(' ');
      if (names.length >= 2) {
        return '${names[0][0]}${names[1][0]}'.toUpperCase();
      }
      return names[0][0].toUpperCase();
    }
    return phoneNumber.substring(phoneNumber.length - 2);
  }
}

@freezed
class AuthState with _$AuthState {
  const factory AuthState({
    @Default(false) bool isLoading,
    @Default(false) bool isAuthenticated,
    User? user,
    String? error,
  }) = _AuthState;

  const AuthState._();

  bool get hasError => error != null && error!.isNotEmpty;
}

