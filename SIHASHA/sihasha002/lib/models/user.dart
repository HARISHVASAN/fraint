import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 80)
@JsonSerializable()
class User extends Equatable {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String phoneNumber;
  
  @HiveField(2)
  final String name;
  
  @HiveField(3)
  final UserRole role;
  
  @HiveField(4)
  final String? email;
  
  @HiveField(5)
  final String? photoUrl;
  
  @HiveField(6)
  final String? phcId;
  
  @HiveField(7)
  final String? village;
  
  @HiveField(8)
  final String? ward;
  
  @HiveField(9)
  final String? district;
  
  @HiveField(10)
  final String? state;
  
  @HiveField(11)
  final bool isActive;
  
  @HiveField(12)
  final DateTime? lastLoginAt;
  
  @HiveField(13)
  final DateTime createdAt;
  
  @HiveField(14)
  final DateTime updatedAt;
  
  @HiveField(15)
  final String? createdBy;
  
  @HiveField(16)
  final String? updatedBy;
  
  @HiveField(17)
  final SyncStatus syncStatus;

  const User({
    required this.id,
    required this.phoneNumber,
    required this.name,
    required this.role,
    this.email,
    this.photoUrl,
    this.phcId,
    this.village,
    this.ward,
    this.district,
    this.state,
    this.isActive = true,
    this.lastLoginAt,
    required this.createdAt,
    required this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.syncStatus = SyncStatus.pending,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    String? id,
    String? phoneNumber,
    String? name,
    UserRole? role,
    String? email,
    String? photoUrl,
    String? phcId,
    String? village,
    String? ward,
    String? district,
    String? state,
    bool? isActive,
    DateTime? lastLoginAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    SyncStatus? syncStatus,
  }) {
    return User(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      phcId: phcId ?? this.phcId,
      village: village ?? this.village,
      ward: ward ?? this.ward,
      district: district ?? this.district,
      state: state ?? this.state,
      isActive: isActive ?? this.isActive,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  @override
  List<Object?> get props => [
    id,
    phoneNumber,
    name,
    role,
    email,
    photoUrl,
    phcId,
    village,
    ward,
    district,
    state,
    isActive,
    lastLoginAt,
    createdAt,
    updatedAt,
    createdBy,
    updatedBy,
    syncStatus,
  ];
}

enum UserRole {
  @HiveField(0)
  asha,
  @HiveField(1)
  phc,
  @HiveField(2)
  admin,
}

@HiveType(typeId: 81)
@JsonSerializable()
class UserSession extends Equatable {
  @HiveField(0)
  final String userId;
  
  @HiveField(1)
  final String token;
  
  @HiveField(2)
  final DateTime loginAt;
  
  @HiveField(3)
  final DateTime? logoutAt;
  
  @HiveField(4)
  final String? deviceId;
  
  @HiveField(5)
  final String? deviceInfo;
  
  @HiveField(6)
  final bool isActive;

  const UserSession({
    required this.userId,
    required this.token,
    required this.loginAt,
    this.logoutAt,
    this.deviceId,
    this.deviceInfo,
    this.isActive = true,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) => _$UserSessionFromJson(json);
  Map<String, dynamic> toJson() => _$UserSessionToJson(this);

  UserSession copyWith({
    String? userId,
    String? token,
    DateTime? loginAt,
    DateTime? logoutAt,
    String? deviceId,
    String? deviceInfo,
    bool? isActive,
  }) {
    return UserSession(
      userId: userId ?? this.userId,
      token: token ?? this.token,
      loginAt: loginAt ?? this.loginAt,
      logoutAt: logoutAt ?? this.logoutAt,
      deviceId: deviceId ?? this.deviceId,
      deviceInfo: deviceInfo ?? this.deviceInfo,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [
    userId,
    token,
    loginAt,
    logoutAt,
    deviceId,
    deviceInfo,
    isActive,
  ];
}

@HiveType(typeId: 82)
@JsonSerializable()
class ConsentRecord extends Equatable {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String patientId;
  
  @HiveField(2)
  final String purpose;
  
  @HiveField(3)
  final ConsentStatus status;
  
  @HiveField(4)
  final DateTime? givenAt;
  
  @HiveField(5)
  final String? givenBy;
  
  @HiveField(6)
  final DateTime? revokedAt;
  
  @HiveField(7)
  final String? revokedBy;
  
  @HiveField(8)
  final DateTime? expiresAt;
  
  @HiveField(9)
  final String? notes;
  
  @HiveField(10)
  final DateTime createdAt;
  
  @HiveField(11)
  final DateTime updatedAt;
  
  @HiveField(12)
  final SyncStatus syncStatus;

  const ConsentRecord({
    required this.id,
    required this.patientId,
    required this.purpose,
    required this.status,
    this.givenAt,
    this.givenBy,
    this.revokedAt,
    this.revokedBy,
    this.expiresAt,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  });

  factory ConsentRecord.fromJson(Map<String, dynamic> json) => _$ConsentRecordFromJson(json);
  Map<String, dynamic> toJson() => _$ConsentRecordToJson(this);

  ConsentRecord copyWith({
    String? id,
    String? patientId,
    String? purpose,
    ConsentStatus? status,
    DateTime? givenAt,
    String? givenBy,
    DateTime? revokedAt,
    String? revokedBy,
    DateTime? expiresAt,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
  }) {
    return ConsentRecord(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      purpose: purpose ?? this.purpose,
      status: status ?? this.status,
      givenAt: givenAt ?? this.givenAt,
      givenBy: givenBy ?? this.givenBy,
      revokedAt: revokedAt ?? this.revokedAt,
      revokedBy: revokedBy ?? this.revokedBy,
      expiresAt: expiresAt ?? this.expiresAt,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  @override
  List<Object?> get props => [
    id,
    patientId,
    purpose,
    status,
    givenAt,
    givenBy,
    revokedAt,
    revokedBy,
    expiresAt,
    notes,
    createdAt,
    updatedAt,
    syncStatus,
  ];
}

enum ConsentStatus {
  @HiveField(0)
  notGiven,
  @HiveField(1)
  given,
  @HiveField(2)
  revoked,
  @HiveField(3)
  expired,
}
