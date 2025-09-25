import 'package:hive/hive.dart';

// part 'vaccination_model.g.dart';

@HiveType(typeId: 3)
class VaccinationModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String patientId;
  @HiveField(2)
  final String vaccineName;
  @HiveField(3)
  final DateTime dueDate;
  @HiveField(4)
  final DateTime? givenDate;
  @HiveField(5)
  final String status;
  @HiveField(6)
  final String batchNumber;
  @HiveField(7)
  final String manufacturer;
  @HiveField(8)
  final String site;
  @HiveField(9)
  final String reaction;
  @HiveField(10)
  final String notes;
  @HiveField(11)
  final String givenBy;
  @HiveField(12)
  final String nextDueDate;
  @HiveField(13)
  final String ageGroup;
  @HiveField(14)
  final String vaccineType;
  @HiveField(15)
  final String dosage;
  @HiveField(16)
  final String route;
  @HiveField(17)
  final String syncStatus;
  @HiveField(18)
  final DateTime createdAt;
  @HiveField(19)
  final DateTime updatedAt;

  VaccinationModel({
    required this.id,
    required this.patientId,
    required this.vaccineName,
    required this.dueDate,
    this.givenDate,
    required this.status,
    required this.batchNumber,
    required this.manufacturer,
    required this.site,
    required this.reaction,
    required this.notes,
    required this.givenBy,
    required this.nextDueDate,
    required this.ageGroup,
    required this.vaccineType,
    required this.dosage,
    required this.route,
    required this.syncStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VaccinationModel.fromJson(Map<String, dynamic> json) {
    return VaccinationModel(
      id: json['id'] ?? '',
      patientId: json['patientId'] ?? '',
      vaccineName: json['vaccineName'] ?? '',
      dueDate: DateTime.parse(json['dueDate']),
      givenDate: json['givenDate'] != null 
          ? DateTime.parse(json['givenDate']) 
          : null,
      status: json['status'] ?? '',
      batchNumber: json['batchNumber'] ?? '',
      manufacturer: json['manufacturer'] ?? '',
      site: json['site'] ?? '',
      reaction: json['reaction'] ?? '',
      notes: json['notes'] ?? '',
      givenBy: json['givenBy'] ?? '',
      nextDueDate: json['nextDueDate'] ?? '',
      ageGroup: json['ageGroup'] ?? '',
      vaccineType: json['vaccineType'] ?? '',
      dosage: json['dosage'] ?? '',
      route: json['route'] ?? '',
      syncStatus: json['syncStatus'] ?? 'pending',
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'vaccineName': vaccineName,
      'dueDate': dueDate.toIso8601String(),
      'givenDate': givenDate?.toIso8601String(),
      'status': status,
      'batchNumber': batchNumber,
      'manufacturer': manufacturer,
      'site': site,
      'reaction': reaction,
      'notes': notes,
      'givenBy': givenBy,
      'nextDueDate': nextDueDate,
      'ageGroup': ageGroup,
      'vaccineType': vaccineType,
      'dosage': dosage,
      'route': route,
      'syncStatus': syncStatus,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  VaccinationModel copyWith({
    String? id,
    String? patientId,
    String? vaccineName,
    DateTime? dueDate,
    DateTime? givenDate,
    String? status,
    String? batchNumber,
    String? manufacturer,
    String? site,
    String? reaction,
    String? notes,
    String? givenBy,
    String? nextDueDate,
    String? ageGroup,
    String? vaccineType,
    String? dosage,
    String? route,
    String? syncStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VaccinationModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      vaccineName: vaccineName ?? this.vaccineName,
      dueDate: dueDate ?? this.dueDate,
      givenDate: givenDate ?? this.givenDate,
      status: status ?? this.status,
      batchNumber: batchNumber ?? this.batchNumber,
      manufacturer: manufacturer ?? this.manufacturer,
      site: site ?? this.site,
      reaction: reaction ?? this.reaction,
      notes: notes ?? this.notes,
      givenBy: givenBy ?? this.givenBy,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      ageGroup: ageGroup ?? this.ageGroup,
      vaccineType: vaccineType ?? this.vaccineType,
      dosage: dosage ?? this.dosage,
      route: route ?? this.route,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Getters for PatientProvider compatibility
  bool get isDueSoon {
    final now = DateTime.now();
    return status == 'scheduled' && 
           dueDate.isBefore(now.add(const Duration(days: 7))) &&
           dueDate.isAfter(now);
  }

  bool get isOverdue {
    final now = DateTime.now();
    return status == 'scheduled' && dueDate.isBefore(now);
  }

  bool get isAdministered => status == 'administered';
  bool get isScheduled => status == 'scheduled';
  bool get isMissed => status == 'missed';
}