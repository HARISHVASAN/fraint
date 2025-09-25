import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'fhir_models.dart';
import 'patient.dart';

part 'immunization.g.dart';

@HiveType(typeId: 40)
@JsonSerializable()
class Immunization extends FhirResource {
  @HiveField(10)
  final List<Identifier>? identifier;
  
  @HiveField(11)
  final String? status;
  
  @HiveField(12)
  final CodeableConcept? statusReason;
  
  @HiveField(13)
  final CodeableConcept? vaccineCode;
  
  @HiveField(14)
  final Reference? patient;
  
  @HiveField(15)
  final Reference? encounter;
  
  @HiveField(16)
  final DateTime? occurrenceDateTime;
  
  @HiveField(17)
  final String? occurrenceString;
  
  @HiveField(18)
  final bool? recorded;
  
  @HiveField(19)
  final bool? primarySource;
  
  @HiveField(20)
  final CodeableConcept? reportOrigin;
  
  @HiveField(21)
  final Reference? location;
  
  @HiveField(22)
  final Reference? manufacturer;
  
  @HiveField(23)
  final String? lotNumber;
  
  @HiveField(24)
  final DateTime? expirationDate;
  
  @HiveField(25)
  final CodeableConcept? site;
  
  @HiveField(26)
  final CodeableConcept? route;
  
  @HiveField(27)
  final Quantity? doseQuantity;
  
  @HiveField(28)
  final List<ImmunizationPerformer>? performer;
  
  @HiveField(29)
  final List<ImmunizationNote>? note;
  
  @HiveField(30)
  final List<CodeableConcept>? reasonCode;
  
  @HiveField(31)
  final List<Reference>? reasonReference;
  
  @HiveField(32)
  final bool? isSubpotent;
  
  @HiveField(33)
  final List<CodeableConcept>? subpotentReason;
  
  @HiveField(34)
  final List<ImmunizationEducation>? education;
  
  @HiveField(35)
  final List<CodeableConcept>? programEligibility;
  
  @HiveField(36)
  final CodeableConcept? fundingSource;
  
  @HiveField(37)
  final List<ImmunizationReaction>? reaction;
  
  @HiveField(38)
  final List<ImmunizationProtocolApplied>? protocolApplied;

  // Custom fields for NIS tracking
  @HiveField(39)
  final String? vaccineName;
  
  @HiveField(40)
  final int? doseNumber;
  
  @HiveField(41)
  final int? totalDoses;
  
  @HiveField(42)
  final DateTime? dueDate;
  
  @HiveField(43)
  final bool? isOverdue;
  
  @HiveField(44)
  final String? batchNumber;
  
  @HiveField(45)
  final String? administeredBy;
  
  @HiveField(46)
  final String? ashaWorkerId;
  
  @HiveField(47)
  final String? phcId;
  
  @HiveField(48)
  final String? village;
  
  @HiveField(49)
  final String? ward;
  
  @HiveField(50)
  final List<String>? aefiNotes; // Adverse Events Following Immunization
  
  @HiveField(51)
  final DateTime? createdAt;
  
  @HiveField(52)
  final DateTime? updatedAt;
  
  @HiveField(53)
  final String? createdBy;
  
  @HiveField(54)
  final String? updatedBy;
  
  @HiveField(55)
  final SyncStatus syncStatus;

  const Immunization({
    required super.id,
    super.resourceType = 'Immunization',
    super.meta,
    super.extension,
    super.modifierExtension,
    this.identifier,
    this.status,
    this.statusReason,
    this.vaccineCode,
    this.patient,
    this.encounter,
    this.occurrenceDateTime,
    this.occurrenceString,
    this.recorded,
    this.primarySource,
    this.reportOrigin,
    this.location,
    this.manufacturer,
    this.lotNumber,
    this.expirationDate,
    this.site,
    this.route,
    this.doseQuantity,
    this.performer,
    this.note,
    this.reasonCode,
    this.reasonReference,
    this.isSubpotent,
    this.subpotentReason,
    this.education,
    this.programEligibility,
    this.fundingSource,
    this.reaction,
    this.protocolApplied,
    this.vaccineName,
    this.doseNumber,
    this.totalDoses,
    this.dueDate,
    this.isOverdue,
    this.batchNumber,
    this.administeredBy,
    this.ashaWorkerId,
    this.phcId,
    this.village,
    this.ward,
    this.aefiNotes,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.syncStatus = SyncStatus.pending,
  });

  factory Immunization.fromJson(Map<String, dynamic> json) => _$ImmunizationFromJson(json);
  Map<String, dynamic> toJson() => _$ImmunizationToJson(this);

  Immunization copyWith({
    String? id,
    String? resourceType,
    Meta? meta,
    List<Extension>? extension,
    List<Extension>? modifierExtension,
    List<Identifier>? identifier,
    String? status,
    CodeableConcept? statusReason,
    CodeableConcept? vaccineCode,
    Reference? patient,
    Reference? encounter,
    DateTime? occurrenceDateTime,
    String? occurrenceString,
    bool? recorded,
    bool? primarySource,
    CodeableConcept? reportOrigin,
    Reference? location,
    Reference? manufacturer,
    String? lotNumber,
    DateTime? expirationDate,
    CodeableConcept? site,
    CodeableConcept? route,
    Quantity? doseQuantity,
    List<ImmunizationPerformer>? performer,
    List<ImmunizationNote>? note,
    List<CodeableConcept>? reasonCode,
    List<Reference>? reasonReference,
    bool? isSubpotent,
    List<CodeableConcept>? subpotentReason,
    List<ImmunizationEducation>? education,
    List<CodeableConcept>? programEligibility,
    CodeableConcept? fundingSource,
    List<ImmunizationReaction>? reaction,
    List<ImmunizationProtocolApplied>? protocolApplied,
    String? vaccineName,
    int? doseNumber,
    int? totalDoses,
    DateTime? dueDate,
    bool? isOverdue,
    String? batchNumber,
    String? administeredBy,
    String? ashaWorkerId,
    String? phcId,
    String? village,
    String? ward,
    List<String>? aefiNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    SyncStatus? syncStatus,
  }) {
    return Immunization(
      id: id ?? this.id,
      resourceType: resourceType ?? this.resourceType,
      meta: meta ?? this.meta,
      extension: extension ?? this.extension,
      modifierExtension: modifierExtension ?? this.modifierExtension,
      identifier: identifier ?? this.identifier,
      status: status ?? this.status,
      statusReason: statusReason ?? this.statusReason,
      vaccineCode: vaccineCode ?? this.vaccineCode,
      patient: patient ?? this.patient,
      encounter: encounter ?? this.encounter,
      occurrenceDateTime: occurrenceDateTime ?? this.occurrenceDateTime,
      occurrenceString: occurrenceString ?? this.occurrenceString,
      recorded: recorded ?? this.recorded,
      primarySource: primarySource ?? this.primarySource,
      reportOrigin: reportOrigin ?? this.reportOrigin,
      location: location ?? this.location,
      manufacturer: manufacturer ?? this.manufacturer,
      lotNumber: lotNumber ?? this.lotNumber,
      expirationDate: expirationDate ?? this.expirationDate,
      site: site ?? this.site,
      route: route ?? this.route,
      doseQuantity: doseQuantity ?? this.doseQuantity,
      performer: performer ?? this.performer,
      note: note ?? this.note,
      reasonCode: reasonCode ?? this.reasonCode,
      reasonReference: reasonReference ?? this.reasonReference,
      isSubpotent: isSubpotent ?? this.isSubpotent,
      subpotentReason: subpotentReason ?? this.subpotentReason,
      education: education ?? this.education,
      programEligibility: programEligibility ?? this.programEligibility,
      fundingSource: fundingSource ?? this.fundingSource,
      reaction: reaction ?? this.reaction,
      protocolApplied: protocolApplied ?? this.protocolApplied,
      vaccineName: vaccineName ?? this.vaccineName,
      doseNumber: doseNumber ?? this.doseNumber,
      totalDoses: totalDoses ?? this.totalDoses,
      dueDate: dueDate ?? this.dueDate,
      isOverdue: isOverdue ?? this.isOverdue,
      batchNumber: batchNumber ?? this.batchNumber,
      administeredBy: administeredBy ?? this.administeredBy,
      ashaWorkerId: ashaWorkerId ?? this.ashaWorkerId,
      phcId: phcId ?? this.phcId,
      village: village ?? this.village,
      ward: ward ?? this.ward,
      aefiNotes: aefiNotes ?? this.aefiNotes,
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
    statusReason,
    vaccineCode,
    patient,
    encounter,
    occurrenceDateTime,
    occurrenceString,
    recorded,
    primarySource,
    reportOrigin,
    location,
    manufacturer,
    lotNumber,
    expirationDate,
    site,
    route,
    doseQuantity,
    performer,
    note,
    reasonCode,
    reasonReference,
    isSubpotent,
    subpotentReason,
    education,
    programEligibility,
    fundingSource,
    reaction,
    protocolApplied,
    vaccineName,
    doseNumber,
    totalDoses,
    dueDate,
    isOverdue,
    batchNumber,
    administeredBy,
    ashaWorkerId,
    phcId,
    village,
    ward,
    aefiNotes,
    createdAt,
    updatedAt,
    createdBy,
    updatedBy,
    syncStatus,
  ];
}

@HiveType(typeId: 41)
@JsonSerializable()
class ImmunizationPerformer extends Equatable {
  @HiveField(0)
  final CodeableConcept? function;
  
  @HiveField(1)
  final Reference? actor;

  const ImmunizationPerformer({
    this.function,
    this.actor,
  });

  factory ImmunizationPerformer.fromJson(Map<String, dynamic> json) => _$ImmunizationPerformerFromJson(json);
  Map<String, dynamic> toJson() => _$ImmunizationPerformerToJson(this);

  @override
  List<Object?> get props => [function, actor];
}

@HiveType(typeId: 42)
@JsonSerializable()
class ImmunizationNote extends Equatable {
  @HiveField(0)
  final String? text;
  
  @HiveField(1)
  final DateTime? time;

  const ImmunizationNote({
    this.text,
    this.time,
  });

  factory ImmunizationNote.fromJson(Map<String, dynamic> json) => _$ImmunizationNoteFromJson(json);
  Map<String, dynamic> toJson() => _$ImmunizationNoteToJson(this);

  @override
  List<Object?> get props => [text, time];
}

@HiveType(typeId: 43)
@JsonSerializable()
class ImmunizationEducation extends Equatable {
  @HiveField(0)
  final String? documentType;
  
  @HiveField(1)
  final String? reference;
  
  @HiveField(2)
  final DateTime? publicationDate;
  
  @HiveField(3)
  final DateTime? presentationDate;

  const ImmunizationEducation({
    this.documentType,
    this.reference,
    this.publicationDate,
    this.presentationDate,
  });

  factory ImmunizationEducation.fromJson(Map<String, dynamic> json) => _$ImmunizationEducationFromJson(json);
  Map<String, dynamic> toJson() => _$ImmunizationEducationToJson(this);

  @override
  List<Object?> get props => [documentType, reference, publicationDate, presentationDate];
}

@HiveType(typeId: 44)
@JsonSerializable()
class ImmunizationReaction extends Equatable {
  @HiveField(0)
  final DateTime? date;
  
  @HiveField(1)
  final Reference? detail;
  
  @HiveField(2)
  final bool? reported;

  const ImmunizationReaction({
    this.date,
    this.detail,
    this.reported,
  });

  factory ImmunizationReaction.fromJson(Map<String, dynamic> json) => _$ImmunizationReactionFromJson(json);
  Map<String, dynamic> toJson() => _$ImmunizationReactionToJson(this);

  @override
  List<Object?> get props => [date, detail, reported];
}

@HiveType(typeId: 45)
@JsonSerializable()
class ImmunizationProtocolApplied extends Equatable {
  @HiveField(0)
  final String? series;
  
  @HiveField(1)
  final Reference? authority;
  
  @HiveField(2)
  final List<CodeableConcept>? targetDisease;
  
  @HiveField(3)
  final int? doseNumberPositiveInt;
  
  @HiveField(4)
  final String? doseNumberString;
  
  @HiveField(5)
  final String? seriesDosesPositiveInt;
  
  @HiveField(6)
  final String? seriesDosesString;

  const ImmunizationProtocolApplied({
    this.series,
    this.authority,
    this.targetDisease,
    this.doseNumberPositiveInt,
    this.doseNumberString,
    this.seriesDosesPositiveInt,
    this.seriesDosesString,
  });

  factory ImmunizationProtocolApplied.fromJson(Map<String, dynamic> json) => _$ImmunizationProtocolAppliedFromJson(json);
  Map<String, dynamic> toJson() => _$ImmunizationProtocolAppliedToJson(this);

  @override
  List<Object?> get props => [
    series,
    authority,
    targetDisease,
    doseNumberPositiveInt,
    doseNumberString,
    seriesDosesPositiveInt,
    seriesDosesString,
  ];
}
