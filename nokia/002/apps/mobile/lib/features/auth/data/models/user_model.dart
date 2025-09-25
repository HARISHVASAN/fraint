import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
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
  }) = _UserModel;

  const UserModel._();

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);

  factory UserModel.fromEntity(User user) => UserModel(
        id: user.id,
        phoneNumber: user.phoneNumber,
        fullName: user.fullName,
        email: user.email,
        profileImageUrl: user.profileImageUrl,
        createdAt: user.createdAt,
        updatedAt: user.updatedAt,
        isVerified: user.isVerified,
        isDriver: user.isDriver,
        vehicleId: user.vehicleId,
        rating: user.rating,
        totalRides: user.totalRides,
      );

  User toEntity() => User(
        id: id,
        phoneNumber: phoneNumber,
        fullName: fullName,
        email: email,
        profileImageUrl: profileImageUrl,
        createdAt: createdAt,
        updatedAt: updatedAt,
        isVerified: isVerified,
        isDriver: isDriver,
        vehicleId: vehicleId,
        rating: rating,
        totalRides: totalRides,
      );
}

