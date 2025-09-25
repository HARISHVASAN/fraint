import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 1)
class UserModel extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final String phoneNumber;
  
  @HiveField(3)
  final String email;
  
  @HiveField(4)
  final String role; // asha_worker or phc_staff
  
  @HiveField(5)
  final String designation;
  
  @HiveField(6)
  final String phcId;
  
  @HiveField(7)
  final String phcName;
  
  @HiveField(8)
  final String district;
  
  @HiveField(9)
  final String state;
  
  @HiveField(10)
  final String village;
  
  @HiveField(11)
  final DateTime registrationDate;
  
  @HiveField(12)
  final bool isActive;
  
  @HiveField(13)
  final String syncStatus;
  
  @HiveField(14)
  final DateTime lastLogin;
  
  @HiveField(15)
  final String profileImageUrl;
  
  @HiveField(16)
  final List<String> assignedVillages;
  
  @HiveField(17)
  final String supervisorId;
  
  @HiveField(18)
  final String supervisorName;
  
  @HiveField(19)
  final Map<String, dynamic> permissions;

  UserModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.email = '',
    required this.role,
    required this.designation,
    required this.phcId,
    required this.phcName,
    required this.district,
    required this.state,
    required this.village,
    required this.registrationDate,
    this.isActive = true,
    this.syncStatus = 'pending',
    required this.lastLogin,
    this.profileImageUrl = '',
    this.assignedVillages = const [],
    this.supervisorId = '',
    this.supervisorName = '',
    this.permissions = const {},
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      designation: json['designation'] ?? '',
      phcId: json['phcId'] ?? '',
      phcName: json['phcName'] ?? '',
      district: json['district'] ?? '',
      state: json['state'] ?? '',
      village: json['village'] ?? '',
      registrationDate: DateTime.parse(json['registrationDate']),
      isActive: json['isActive'] ?? true,
      syncStatus: json['syncStatus'] ?? 'pending',
      lastLogin: DateTime.parse(json['lastLogin']),
      profileImageUrl: json['profileImageUrl'] ?? '',
      assignedVillages: List<String>.from(json['assignedVillages'] ?? []),
      supervisorId: json['supervisorId'] ?? '',
      supervisorName: json['supervisorName'] ?? '',
      permissions: Map<String, dynamic>.from(json['permissions'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'email': email,
      'role': role,
      'designation': designation,
      'phcId': phcId,
      'phcName': phcName,
      'district': district,
      'state': state,
      'village': village,
      'registrationDate': registrationDate.toIso8601String(),
      'isActive': isActive,
      'syncStatus': syncStatus,
      'lastLogin': lastLogin.toIso8601String(),
      'profileImageUrl': profileImageUrl,
      'assignedVillages': assignedVillages,
      'supervisorId': supervisorId,
      'supervisorName': supervisorName,
      'permissions': permissions,
    };
  }

  bool get isASHAWorker => role == 'asha_worker';
  bool get isPHCStaff => role == 'phc_staff';
  
  bool hasPermission(String permission) {
    return permissions[permission] == true;
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? email,
    String? role,
    String? designation,
    String? phcId,
    String? phcName,
    String? district,
    String? state,
    String? village,
    DateTime? registrationDate,
    bool? isActive,
    String? syncStatus,
    DateTime? lastLogin,
    String? profileImageUrl,
    List<String>? assignedVillages,
    String? supervisorId,
    String? supervisorName,
    Map<String, dynamic>? permissions,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      role: role ?? this.role,
      designation: designation ?? this.designation,
      phcId: phcId ?? this.phcId,
      phcName: phcName ?? this.phcName,
      district: district ?? this.district,
      state: state ?? this.state,
      village: village ?? this.village,
      registrationDate: registrationDate ?? this.registrationDate,
      isActive: isActive ?? this.isActive,
      syncStatus: syncStatus ?? this.syncStatus,
      lastLogin: lastLogin ?? this.lastLogin,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      assignedVillages: assignedVillages ?? this.assignedVillages,
      supervisorId: supervisorId ?? this.supervisorId,
      supervisorName: supervisorName ?? this.supervisorName,
      permissions: permissions ?? this.permissions,
    );
  }
}


