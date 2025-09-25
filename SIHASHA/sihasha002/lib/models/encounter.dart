import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'fhir_models.dart';
import 'patient.dart';

part 'encounter.g.dart';

@HiveType(typeId: 30)
@JsonSerializable()
class Encounter extends FhirResource {
  @HiveField(10)
  final List<Identifier>? identifier;
  
  @HiveField(11)
  final String? status;
  
  @HiveField(12)
  final List<EncounterStatusHistory>? statusHistory;
  
  @HiveField(13)
  final Coding? class_;
  
  @HiveField(14)
  final List<Coding>? classHistory;
  
  @HiveField(15)
  final List<CodeableConcept>? type;
  
  @HiveField(16)
  final CodeableConcept? serviceType;
  
  @HiveField(17)
  final CodeableConcept? priority;
  
  @HiveField(18)
  final Reference? subject;
  
  @HiveField(19)
  final List<Reference>? episodeOfCare;
  
  @HiveField(20)
  final List<Reference>? basedOn;
  
  @HiveField(21)
  final List<EncounterParticipant>? participant;
  
  @HiveField(22)
  final List<Reference>? appointment;
  
  @HiveField(23)
  final Period? period;
  
  @HiveField(24)
  final Duration? length;
  
  @HiveField(25)
  final List<CodeableConcept>? reasonCode;
  
  @HiveField(26)
  final List<Reference>? reasonReference;
  
  @HiveField(27)
  final List<EncounterDiagnosis>? diagnosis;
  
  @HiveField(28)
  final List<Reference>? account;
  
  @HiveField(29)
  final EncounterHospitalization? hospitalization;
  
  @HiveField(30)
  final List<Reference>? location;
  
  @HiveField(31)
  final Reference? serviceProvider;
  
  @HiveField(32)
  final Reference? partOf;

  // Custom fields for ASHA/PHC workflow
  @HiveField(33)
  final EncounterType encounterType;
  
  @HiveField(34)
  final String? visitNumber;
  
  @HiveField(35)
  final String? ashaWorkerId;
  
  @HiveField(36)
  final String? phcId;
  
  @HiveField(37)
  final String? village;
  
  @HiveField(38)
  final String? ward;
  
  @HiveField(39)
  final List<VitalSign>? vitalSigns;
  
  @HiveField(40)
  final List<Observation>? observations;
  
  @HiveField(41)
  final List<String>? complaints;
  
  @HiveField(42)
  final List<String>? findings;
  
  @HiveField(43)
  final String? diagnosis;
  
  @HiveField(44)
  final String? treatment;
  
  @HiveField(45)
  final String? followUpInstructions;
  
  @HiveField(46)
  final DateTime? nextVisitDate;
  
  @HiveField(47)
  final DateTime? createdAt;
  
  @HiveField(48)
  final DateTime? updatedAt;
  
  @HiveField(49)
  final String? createdBy;
  
  @HiveField(50)
  final String? updatedBy;
  
  @HiveField(51)
  final SyncStatus syncStatus;

  const Encounter({
    required super.id,
    super.resourceType = 'Encounter',
    super.meta,
    super.extension,
    super.modifierExtension,
    this.identifier,
    this.status,
    this.statusHistory,
    this.class_,
    this.classHistory,
    this.type,
    this.serviceType,
    this.priority,
    this.subject,
    this.episodeOfCare,
    this.basedOn,
    this.participant,
    this.appointment,
    this.period,
    this.length,
    this.reasonCode,
    this.reasonReference,
    this.diagnosis,
    this.account,
    this.hospitalization,
    this.location,
    this.serviceProvider,
    this.partOf,
    required this.encounterType,
    this.visitNumber,
    this.ashaWorkerId,
    this.phcId,
    this.village,
    this.ward,
    this.vitalSigns,
    this.observations,
    this.complaints,
    this.findings,
    this.diagnosis,
    this.treatment,
    this.followUpInstructions,
    this.nextVisitDate,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.syncStatus = SyncStatus.pending,
  });

  factory Encounter.fromJson(Map<String, dynamic> json) => _$EncounterFromJson(json);
  Map<String, dynamic> toJson() => _$EncounterToJson(this);

  Encounter copyWith({
    String? id,
    String? resourceType,
    Meta? meta,
    List<Extension>? extension,
    List<Extension>? modifierExtension,
    List<Identifier>? identifier,
    String? status,
    List<EncounterStatusHistory>? statusHistory,
    Coding? class_,
    List<Coding>? classHistory,
    List<CodeableConcept>? type,
    CodeableConcept? serviceType,
    CodeableConcept? priority,
    Reference? subject,
    List<Reference>? episodeOfCare,
    List<Reference>? basedOn,
    List<EncounterParticipant>? participant,
    List<Reference>? appointment,
    Period? period,
    Duration? length,
    List<CodeableConcept>? reasonCode,
    List<Reference>? reasonReference,
    List<EncounterDiagnosis>? diagnosis,
    List<Reference>? account,
    EncounterHospitalization? hospitalization,
    List<Reference>? location,
    Reference? serviceProvider,
    Reference? partOf,
    EncounterType? encounterType,
    String? visitNumber,
    String? ashaWorkerId,
    String? phcId,
    String? village,
    String? ward,
    List<VitalSign>? vitalSigns,
    List<Observation>? observations,
    List<String>? complaints,
    List<String>? findings,
    String? diagnosis,
    String? treatment,
    String? followUpInstructions,
    DateTime? nextVisitDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    SyncStatus? syncStatus,
  }) {
    return Encounter(
      id: id ?? this.id,
      resourceType: resourceType ?? this.resourceType,
      meta: meta ?? this.meta,
      extension: extension ?? this.extension,
      modifierExtension: modifierExtension ?? this.modifierExtension,
      identifier: identifier ?? this.identifier,
      status: status ?? this.status,
      statusHistory: statusHistory ?? this.statusHistory,
      class_: class_ ?? this.class_,
      classHistory: classHistory ?? this.classHistory,
      type: type ?? this.type,
      serviceType: serviceType ?? this.serviceType,
      priority: priority ?? this.priority,
      subject: subject ?? this.subject,
      episodeOfCare: episodeOfCare ?? this.episodeOfCare,
      basedOn: basedOn ?? this.basedOn,
      participant: participant ?? this.participant,
      appointment: appointment ?? this.appointment,
      period: period ?? this.period,
      length: length ?? this.length,
      reasonCode: reasonCode ?? this.reasonCode,
      reasonReference: reasonReference ?? this.reasonReference,
      diagnosis: diagnosis ?? this.diagnosis,
      account: account ?? this.account,
      hospitalization: hospitalization ?? this.hospitalization,
      location: location ?? this.location,
      serviceProvider: serviceProvider ?? this.serviceProvider,
      partOf: partOf ?? this.partOf,
      encounterType: encounterType ?? this.encounterType,
      visitNumber: visitNumber ?? this.visitNumber,
      ashaWorkerId: ashaWorkerId ?? this.ashaWorkerId,
      phcId: phcId ?? this.phcId,
      village: village ?? this.village,
      ward: ward ?? this.ward,
      vitalSigns: vitalSigns ?? this.vitalSigns,
      observations: observations ?? this.observations,
      complaints: complaints ?? this.complaints,
      findings: findings ?? this.findings,
      diagnosis: diagnosis ?? this.diagnosis,
      treatment: treatment ?? this.treatment,
      followUpInstructions: followUpInstructions ?? this.followUpInstructions,
      nextVisitDate: nextVisitDate ?? this.nextVisitDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  @override
  List<Object?> get props => [
    ...super.props,
    identifier,
    status,
    statusHistory,
    class_,
    classHistory,
    type,
    serviceType,
    priority,
    subject,
    episodeOfCare,
    basedOn,
    participant,
    appointment,
    period,
    length,
    reasonCode,
    reasonReference,
    diagnosis,
    account,
    hospitalization,
    location,
    serviceProvider,
    partOf,
    encounterType,
    visitNumber,
    ashaWorkerId,
    phcId,
    village,
    ward,
    vitalSigns,
    observations,
    complaints,
    findings,
    diagnosis,
    treatment,
    followUpInstructions,
    nextVisitDate,
    createdAt,
    updatedAt,
    createdBy,
    updatedBy,
    syncStatus,
  ];
}

@HiveType(typeId: 31)
@JsonSerializable()
class EncounterStatusHistory extends Equatable {
  @HiveField(0)
  final String? status;
  
  @HiveField(1)
  final Period? period;

  const EncounterStatusHistory({
    this.status,
    this.period,
  });

  factory EncounterStatusHistory.fromJson(Map<String, dynamic> json) => _$EncounterStatusHistoryFromJson(json);
  Map<String, dynamic> toJson() => _$EncounterStatusHistoryToJson(this);

  @override
  List<Object?> get props => [status, period];
}

@HiveType(typeId: 32)
@JsonSerializable()
class EncounterParticipant extends Equatable {
  @HiveField(0)
  final List<CodeableConcept>? type;
  
  @HiveField(1)
  final Period? period;
  
  @HiveField(2)
  final Reference? individual;

  const EncounterParticipant({
    this.type,
    this.period,
    this.individual,
  });

  factory EncounterParticipant.fromJson(Map<String, dynamic> json) => _$EncounterParticipantFromJson(json);
  Map<String, dynamic> toJson() => _$EncounterParticipantToJson(this);

  @override
  List<Object?> get props => [type, period, individual];
}

@HiveType(typeId: 33)
@JsonSerializable()
class EncounterDiagnosis extends Equatable {
  @HiveField(0)
  final Reference? condition;
  
  @HiveField(1)
  final CodeableConcept? use;
  
  @HiveField(2)
  final int? rank;

  const EncounterDiagnosis({
    this.condition,
    this.use,
    this.rank,
  });

  factory EncounterDiagnosis.fromJson(Map<String, dynamic> json) => _$EncounterDiagnosisFromJson(json);
  Map<String, dynamic> toJson() => _$EncounterDiagnosisToJson(this);

  @override
  List<Object?> get props => [condition, use, rank];
}

@HiveType(typeId: 34)
@JsonSerializable()
class EncounterHospitalization extends Equatable {
  @HiveField(0)
  final Identifier? preAdmissionIdentifier;
  
  @HiveField(1)
  final Reference? origin;
  
  @HiveField(2)
  final CodeableConcept? admitSource;
  
  @HiveField(3)
  final CodeableConcept? reAdmission;
  
  @HiveField(4)
  final List<CodeableConcept>? dietPreference;
  
  @HiveField(5)
  final List<CodeableConcept>? specialCourtesy;
  
  @HiveField(6)
  final List<CodeableConcept>? specialArrangement;
  
  @HiveField(7)
  final Reference? destination;
  
  @HiveField(8)
  final CodeableConcept? dischargeDisposition;

  const EncounterHospitalization({
    this.preAdmissionIdentifier,
    this.origin,
    this.admitSource,
    this.reAdmission,
    this.dietPreference,
    this.specialCourtesy,
    this.specialArrangement,
    this.destination,
    this.dischargeDisposition,
  });

  factory EncounterHospitalization.fromJson(Map<String, dynamic> json) => _$EncounterHospitalizationFromJson(json);
  Map<String, dynamic> toJson() => _$EncounterHospitalizationToJson(this);

  @override
  List<Object?> get props => [
    preAdmissionIdentifier,
    origin,
    admitSource,
    reAdmission,
    dietPreference,
    specialCourtesy,
    specialArrangement,
    destination,
    dischargeDisposition,
  ];
}

@HiveType(typeId: 35)
@JsonSerializable()
class Duration extends Equatable {
  @HiveField(0)
  final double? value;
  
  @HiveField(1)
  final String? unit;
  
  @HiveField(2)
  final String? system;
  
  @HiveField(3)
  final String? code;

  const Duration({
    this.value,
    this.unit,
    this.system,
    this.code,
  });

  factory Duration.fromJson(Map<String, dynamic> json) => _$DurationFromJson(json);
  Map<String, dynamic> toJson() => _$DurationToJson(this);

  @override
  List<Object?> get props => [value, unit, system, code];
}

@HiveType(typeId: 36)
@JsonSerializable()
class VitalSign extends Equatable {
  @HiveField(0)
  final String type; // BP, Temperature, Pulse, Weight, Height, etc.
  
  @HiveField(1)
  final double? value;
  
  @HiveField(2)
  final String? unit;
  
  @HiveField(3)
  final String? systolic; // For BP
  
  @HiveField(4)
  final String? diastolic; // For BP
  
  @HiveField(5)
  final DateTime? recordedAt;
  
  @HiveField(6)
  final String? recordedBy;

  const VitalSign({
    required this.type,
    this.value,
    this.unit,
    this.systolic,
    this.diastolic,
    this.recordedAt,
    this.recordedBy,
  });

  factory VitalSign.fromJson(Map<String, dynamic> json) => _$VitalSignFromJson(json);
  Map<String, dynamic> toJson() => _$VitalSignToJson(this);

  @override
  List<Object?> get props => [type, value, unit, systolic, diastolic, recordedAt, recordedBy];
}

enum EncounterType {
  @HiveField(0)
  anc,
  @HiveField(1)
  childImmunization,
  @HiveField(2)
  generalCheckup,
  @HiveField(3)
  emergency,
  @HiveField(4)
  followUp,
}
