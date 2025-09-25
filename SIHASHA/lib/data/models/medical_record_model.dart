import 'package:hive/hive.dart';

// part 'medical_record_model.g.dart';

@HiveType(typeId: 4)
class MedicalRecordModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String patientId;
  @HiveField(2)
  final DateTime date;
  @HiveField(3)
  final String type;
  @HiveField(4)
  final String diagnosis;
  @HiveField(5)
  final String symptoms;
  @HiveField(6)
  final String treatment;
  @HiveField(7)
  final String medications;
  @HiveField(8)
  final String notes;
  @HiveField(9)
  final String doctorName;
  @HiveField(10)
  final String followUpDate;
  @HiveField(11)
  final String vitalSigns;
  @HiveField(12)
  final String labResults;
  @HiveField(13)
  final String attachments;
  @HiveField(14)
  final String recordedBy;
  @HiveField(15)
  final String syncStatus;
  @HiveField(16)
  final bool isEmergency;
  @HiveField(17)
  final DateTime createdAt;
  @HiveField(18)
  final DateTime updatedAt;

  MedicalRecordModel({
    required this.id,
    required this.patientId,
    required this.date,
    required this.type,
    required this.diagnosis,
    required this.symptoms,
    required this.treatment,
    required this.medications,
    required this.notes,
    required this.doctorName,
    required this.followUpDate,
    required this.vitalSigns,
    required this.labResults,
    required this.attachments,
    required this.recordedBy,
    required this.syncStatus,
    required this.isEmergency,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MedicalRecordModel.fromJson(Map<String, dynamic> json) {
    return MedicalRecordModel(
      id: json['id'] ?? '',
      patientId: json['patientId'] ?? '',
      date: DateTime.parse(json['date']),
      type: json['type'] ?? '',
      diagnosis: json['diagnosis'] ?? '',
      symptoms: json['symptoms'] ?? '',
      treatment: json['treatment'] ?? '',
      medications: json['medications'] ?? '',
      notes: json['notes'] ?? '',
      doctorName: json['doctorName'] ?? '',
      followUpDate: json['followUpDate'] ?? '',
      vitalSigns: json['vitalSigns'] ?? '',
      labResults: json['labResults'] ?? '',
      attachments: json['attachments'] ?? '',
      recordedBy: json['recordedBy'] ?? '',
      syncStatus: json['syncStatus'] ?? 'pending',
      isEmergency: json['isEmergency'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'date': date.toIso8601String(),
      'type': type,
      'diagnosis': diagnosis,
      'symptoms': symptoms,
      'treatment': treatment,
      'medications': medications,
      'notes': notes,
      'doctorName': doctorName,
      'followUpDate': followUpDate,
      'vitalSigns': vitalSigns,
      'labResults': labResults,
      'attachments': attachments,
      'recordedBy': recordedBy,
      'syncStatus': syncStatus,
      'isEmergency': isEmergency,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  MedicalRecordModel copyWith({
    String? id,
    String? patientId,
    DateTime? date,
    String? type,
    String? diagnosis,
    String? symptoms,
    String? treatment,
    String? medications,
    String? notes,
    String? doctorName,
    String? followUpDate,
    String? vitalSigns,
    String? labResults,
    String? attachments,
    String? recordedBy,
    String? syncStatus,
    bool? isEmergency,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MedicalRecordModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      date: date ?? this.date,
      type: type ?? this.type,
      diagnosis: diagnosis ?? this.diagnosis,
      symptoms: symptoms ?? this.symptoms,
      treatment: treatment ?? this.treatment,
      medications: medications ?? this.medications,
      notes: notes ?? this.notes,
      doctorName: doctorName ?? this.doctorName,
      followUpDate: followUpDate ?? this.followUpDate,
      vitalSigns: vitalSigns ?? this.vitalSigns,
      labResults: labResults ?? this.labResults,
      attachments: attachments ?? this.attachments,
      recordedBy: recordedBy ?? this.recordedBy,
      syncStatus: syncStatus ?? this.syncStatus,
      isEmergency: isEmergency ?? this.isEmergency,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}