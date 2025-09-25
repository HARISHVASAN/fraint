import 'package:hive/hive.dart';

// part 'patient_model.g.dart'; // Temporarily commented out until generated

@HiveType(typeId: 0)
class PatientModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final int age;
  @HiveField(3)
  final String gender;
  @HiveField(4)
  final String phoneNumber;
  @HiveField(5)
  final String aadharNumber;
  @HiveField(6)
  final String address;
  @HiveField(7)
  final String village;
  @HiveField(8)
  final String district;
  @HiveField(9)
  final String state;
  @HiveField(10)
  final String pincode;
  @HiveField(11)
  final String bloodGroup;
  @HiveField(12)
  final List<String> allergies;
  @HiveField(13)
  final List<String> chronicConditions;
  @HiveField(14)
  final String emergencyContactName;
  @HiveField(15)
  final String emergencyContactNumber;
  @HiveField(16)
  final bool isPregnant;
  @HiveField(17)
  final DateTime? expectedDeliveryDate;
  @HiveField(18)
  final int numberOfChildren;
  @HiveField(19)
  final bool hasChildren;
  @HiveField(20)
  final String registeredBy;
  @HiveField(21)
  final String syncStatus;
  @HiveField(22)
  final DateTime createdAt;
  @HiveField(23)
  final DateTime updatedAt;
  
  // Family Details
  @HiveField(24)
  final String fatherName;
  @HiveField(25)
  final String motherName;
  @HiveField(26)
  final String spouseName;
  @HiveField(27)
  final int numberOfFamilyMembers;
  
  // Socio-economic Details
  @HiveField(28)
  final String occupation;
  @HiveField(29)
  final String educationLevel;
  @HiveField(30)
  final String incomeLevel;
  
  // Health Details
  @HiveField(31)
  final double? height; // in cm
  @HiveField(32)
  final double? weight; // in kg
  @HiveField(33)
  final bool hasDisability;
  @HiveField(34)
  final String currentMedications;
  
  // Maternal/Child Health
  @HiveField(35)
  final bool childrenImmunized;
  @HiveField(36)
  final String immunizationStatus;

  const PatientModel({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.phoneNumber,
    required this.aadharNumber,
    required this.address,
    required this.village,
    required this.district,
    required this.state,
    required this.pincode,
    required this.bloodGroup,
    required this.allergies,
    required this.chronicConditions,
    required this.emergencyContactName,
    required this.emergencyContactNumber,
    required this.isPregnant,
    this.expectedDeliveryDate,
    required this.numberOfChildren,
    required this.hasChildren,
    required this.registeredBy,
    required this.syncStatus,
    required this.createdAt,
    required this.updatedAt,
    required this.fatherName,
    required this.motherName,
    required this.spouseName,
    required this.numberOfFamilyMembers,
    required this.occupation,
    required this.educationLevel,
    required this.incomeLevel,
    this.height,
    this.weight,
    required this.hasDisability,
    required this.currentMedications,
    required this.childrenImmunized,
    required this.immunizationStatus,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      age: json['age'] ?? 0,
      gender: json['gender'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      aadharNumber: json['aadharNumber'] ?? '',
      address: json['address'] ?? '',
      village: json['village'] ?? '',
      district: json['district'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
      bloodGroup: json['bloodGroup'] ?? 'Unknown',
      allergies: List<String>.from(json['allergies'] ?? []),
      chronicConditions: List<String>.from(json['chronicConditions'] ?? []),
      emergencyContactName: json['emergencyContactName'] ?? '',
      emergencyContactNumber: json['emergencyContactNumber'] ?? '',
      isPregnant: json['isPregnant'] ?? false,
      expectedDeliveryDate: json['expectedDeliveryDate'] != null 
          ? DateTime.parse(json['expectedDeliveryDate']) 
          : null,
      numberOfChildren: json['numberOfChildren'] ?? 0,
      hasChildren: json['hasChildren'] ?? false,
      registeredBy: json['registeredBy'] ?? '',
      syncStatus: json['syncStatus'] ?? 'pending',
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      fatherName: json['fatherName'] ?? '',
      motherName: json['motherName'] ?? '',
      spouseName: json['spouseName'] ?? '',
      numberOfFamilyMembers: json['numberOfFamilyMembers'] ?? 0,
      occupation: json['occupation'] ?? '',
      educationLevel: json['educationLevel'] ?? '',
      incomeLevel: json['incomeLevel'] ?? '',
      height: json['height']?.toDouble(),
      weight: json['weight']?.toDouble(),
      hasDisability: json['hasDisability'] ?? false,
      currentMedications: json['currentMedications'] ?? '',
      childrenImmunized: json['childrenImmunized'] ?? false,
      immunizationStatus: json['immunizationStatus'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'phoneNumber': phoneNumber,
      'aadharNumber': aadharNumber,
      'address': address,
      'village': village,
      'district': district,
      'state': state,
      'pincode': pincode,
      'bloodGroup': bloodGroup,
      'allergies': allergies,
      'chronicConditions': chronicConditions,
      'emergencyContactName': emergencyContactName,
      'emergencyContactNumber': emergencyContactNumber,
      'isPregnant': isPregnant,
      'expectedDeliveryDate': expectedDeliveryDate?.toIso8601String(),
      'numberOfChildren': numberOfChildren,
      'hasChildren': hasChildren,
      'registeredBy': registeredBy,
      'syncStatus': syncStatus,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'fatherName': fatherName,
      'motherName': motherName,
      'spouseName': spouseName,
      'numberOfFamilyMembers': numberOfFamilyMembers,
      'occupation': occupation,
      'educationLevel': educationLevel,
      'incomeLevel': incomeLevel,
      'height': height,
      'weight': weight,
      'hasDisability': hasDisability,
      'currentMedications': currentMedications,
      'childrenImmunized': childrenImmunized,
      'immunizationStatus': immunizationStatus,
    };
  }

  PatientModel copyWith({
    String? id,
    String? name,
    int? age,
    String? gender,
    String? phoneNumber,
    String? aadharNumber,
    String? address,
    String? village,
    String? district,
    String? state,
    String? pincode,
    String? bloodGroup,
    List<String>? allergies,
    List<String>? chronicConditions,
    String? emergencyContactName,
    String? emergencyContactNumber,
    bool? isPregnant,
    DateTime? expectedDeliveryDate,
    int? numberOfChildren,
    bool? hasChildren,
    String? registeredBy,
    String? syncStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? fatherName,
    String? motherName,
    String? spouseName,
    int? numberOfFamilyMembers,
    String? occupation,
    String? educationLevel,
    String? incomeLevel,
    double? height,
    double? weight,
    bool? hasDisability,
    String? currentMedications,
    bool? childrenImmunized,
    String? immunizationStatus,
  }) {
    return PatientModel(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      aadharNumber: aadharNumber ?? this.aadharNumber,
      address: address ?? this.address,
      village: village ?? this.village,
      district: district ?? this.district,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      allergies: allergies ?? this.allergies,
      chronicConditions: chronicConditions ?? this.chronicConditions,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactNumber: emergencyContactNumber ?? this.emergencyContactNumber,
      isPregnant: isPregnant ?? this.isPregnant,
      expectedDeliveryDate: expectedDeliveryDate ?? this.expectedDeliveryDate,
      numberOfChildren: numberOfChildren ?? this.numberOfChildren,
      hasChildren: hasChildren ?? this.hasChildren,
      registeredBy: registeredBy ?? this.registeredBy,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      fatherName: fatherName ?? this.fatherName,
      motherName: motherName ?? this.motherName,
      spouseName: spouseName ?? this.spouseName,
      numberOfFamilyMembers: numberOfFamilyMembers ?? this.numberOfFamilyMembers,
      occupation: occupation ?? this.occupation,
      educationLevel: educationLevel ?? this.educationLevel,
      incomeLevel: incomeLevel ?? this.incomeLevel,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      hasDisability: hasDisability ?? this.hasDisability,
      currentMedications: currentMedications ?? this.currentMedications,
      childrenImmunized: childrenImmunized ?? this.childrenImmunized,
      immunizationStatus: immunizationStatus ?? this.immunizationStatus,
    );
  }
}