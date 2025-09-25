import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'fhir_models.dart';
import 'patient.dart';

part 'care_plan.g.dart';

@HiveType(typeId: 60)
@JsonSerializable()
class CarePlan extends FhirResource {
  @HiveField(10)
  final List<Identifier>? identifier;
  
  @HiveField(11)
  final List<String>? instantiatesCanonical;
  
  @HiveField(12)
  final List<String>? instantiatesUri;
  
  @HiveField(13)
  final List<Reference>? basedOn;
  
  @HiveField(14)
  final List<Reference>? replaces;
  
  @HiveField(15)
  final List<Reference>? partOf;
  
  @HiveField(16)
  final String? status;
  
  @HiveField(17)
  final String? intent;
  
  @HiveField(18)
  final List<CodeableConcept>? category;
  
  @HiveField(19)
  final String? title;
  
  @HiveField(20)
  final String? description;
  
  @HiveField(21)
  final Reference? subject;
  
  @HiveField(22)
  final Reference? encounter;
  
  @HiveField(23)
  final Period? period;
  
  @HiveField(24)
  final DateTime? created;
  
  @HiveField(25)
  final Reference? author;
  
  @HiveField(26)
  final List<Reference>? contributor;
  
  @HiveField(27)
  final List<Reference>? careTeam;
  
  @HiveField(28)
  final List<Reference>? addresses;
  
  @HiveField(29)
  final List<Reference>? supportingInfo;
  
  @HiveField(30)
  final List<Reference>? goal;
  
  @HiveField(31)
  final List<CarePlanActivity>? activity;
  
  @HiveField(32)
  final List<Annotation>? note;

  // Custom fields for ASHA/PHC workflow
  @HiveField(33)
  final CarePlanType carePlanType;
  
  @HiveField(34)
  final String? ashaWorkerId;
  
  @HiveField(35)
  final String? phcId;
  
  @HiveField(36)
  final String? village;
  
  @HiveField(37)
  final String? ward;
  
  @HiveField(38)
  final DateTime? startDate;
  
  @HiveField(39)
  final DateTime? endDate;
  
  @HiveField(40)
  final List<String>? objectives;
  
  @HiveField(41)
  final List<String>? interventions;
  
  @HiveField(42)
  final String? notes;
  
  @HiveField(43)
  final DateTime? createdAt;
  
  @HiveField(44)
  final DateTime? updatedAt;
  
  @HiveField(45)
  final String? createdBy;
  
  @HiveField(46)
  final String? updatedBy;
  
  @HiveField(47)
  final SyncStatus syncStatus;

  const CarePlan({
    required super.id,
    super.resourceType = 'CarePlan',
    super.meta,
    super.extension,
    super.modifierExtension,
    this.identifier,
    this.instantiatesCanonical,
    this.instantiatesUri,
    this.basedOn,
    this.replaces,
    this.partOf,
    this.status,
    this.intent,
    this.category,
    this.title,
    this.description,
    this.subject,
    this.encounter,
    this.period,
    this.created,
    this.author,
    this.contributor,
    this.careTeam,
    this.addresses,
    this.supportingInfo,
    this.goal,
    this.activity,
    this.note,
    required this.carePlanType,
    this.ashaWorkerId,
    this.phcId,
    this.village,
    this.ward,
    this.startDate,
    this.endDate,
    this.objectives,
    this.interventions,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.syncStatus = SyncStatus.pending,
  });

  factory CarePlan.fromJson(Map<String, dynamic> json) => _$CarePlanFromJson(json);
  Map<String, dynamic> toJson() => _$CarePlanToJson(this);

  CarePlan copyWith({
    String? id,
    String? resourceType,
    Meta? meta,
    List<Extension>? extension,
    List<Extension>? modifierExtension,
    List<Identifier>? identifier,
    List<String>? instantiatesCanonical,
    List<String>? instantiatesUri,
    List<Reference>? basedOn,
    List<Reference>? replaces,
    List<Reference>? partOf,
    String? status,
    String? intent,
    List<CodeableConcept>? category,
    String? title,
    String? description,
    Reference? subject,
    Reference? encounter,
    Period? period,
    DateTime? created,
    Reference? author,
    List<Reference>? contributor,
    List<Reference>? careTeam,
    List<Reference>? addresses,
    List<Reference>? supportingInfo,
    List<Reference>? goal,
    List<CarePlanActivity>? activity,
    List<Annotation>? note,
    CarePlanType? carePlanType,
    String? ashaWorkerId,
    String? phcId,
    String? village,
    String? ward,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? objectives,
    List<String>? interventions,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    SyncStatus? syncStatus,
  }) {
    return CarePlan(
      id: id ?? this.id,
      resourceType: resourceType ?? this.resourceType,
      meta: meta ?? this.meta,
      extension: extension ?? this.extension,
      modifierExtension: modifierExtension ?? this.modifierExtension,
      identifier: identifier ?? this.identifier,
      instantiatesCanonical: instantiatesCanonical ?? this.instantiatesCanonical,
      instantiatesUri: instantiatesUri ?? this.instantiatesUri,
      basedOn: basedOn ?? this.basedOn,
      replaces: replaces ?? this.replaces,
      partOf: partOf ?? this.partOf,
      status: status ?? this.status,
      intent: intent ?? this.intent,
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      encounter: encounter ?? this.encounter,
      period: period ?? this.period,
      created: created ?? this.created,
      author: author ?? this.author,
      contributor: contributor ?? this.contributor,
      careTeam: careTeam ?? this.careTeam,
      addresses: addresses ?? this.addresses,
      supportingInfo: supportingInfo ?? this.supportingInfo,
      goal: goal ?? this.goal,
      activity: activity ?? this.activity,
      note: note ?? this.note,
      carePlanType: carePlanType ?? this.carePlanType,
      ashaWorkerId: ashaWorkerId ?? this.ashaWorkerId,
      phcId: phcId ?? this.phcId,
      village: village ?? this.village,
      ward: ward ?? this.ward,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      objectives: objectives ?? this.objectives,
      interventions: interventions ?? this.interventions,
      notes: notes ?? this.notes,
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
    instantiatesCanonical,
    instantiatesUri,
    basedOn,
    replaces,
    partOf,
    status,
    intent,
    category,
    title,
    description,
    subject,
    encounter,
    period,
    created,
    author,
    contributor,
    careTeam,
    addresses,
    supportingInfo,
    goal,
    activity,
    note,
    carePlanType,
    ashaWorkerId,
    phcId,
    village,
    ward,
    startDate,
    endDate,
    objectives,
    interventions,
    notes,
    createdAt,
    updatedAt,
    createdBy,
    updatedBy,
    syncStatus,
  ];
}

@HiveType(typeId: 61)
@JsonSerializable()
class CarePlanActivity extends Equatable {
  @HiveField(0)
  final List<Annotation>? progress;
  
  @HiveField(1)
  final Reference? plannedActivityReference;
  
  @HiveField(2)
  final CarePlanDetail? detail;

  const CarePlanActivity({
    this.progress,
    this.plannedActivityReference,
    this.detail,
  });

  factory CarePlanActivity.fromJson(Map<String, dynamic> json) => _$CarePlanActivityFromJson(json);
  Map<String, dynamic> toJson() => _$CarePlanActivityToJson(this);

  @override
  List<Object?> get props => [progress, plannedActivityReference, detail];
}

@HiveType(typeId: 62)
@JsonSerializable()
class CarePlanDetail extends Equatable {
  @HiveField(0)
  final CodeableConcept? kind;
  
  @HiveField(1)
  final List<Reference>? instantiatesCanonical;
  
  @HiveField(2)
  final List<String>? instantiatesUri;
  
  @HiveField(3)
  final CodeableConcept? code;
  
  @HiveField(4)
  final List<CodeableConcept>? reasonCode;
  
  @HiveField(5)
  final List<Reference>? reasonReference;
  
  @HiveField(6)
  final List<Reference>? goal;
  
  @HiveField(7)
  final String? status;
  
  @HiveField(8)
  final CodeableConcept? statusReason;
  
  @HiveField(9)
  final bool? doNotPerform;
  
  @HiveField(10)
  final Timing? scheduledTiming;
  
  @HiveField(11)
  final Reference? scheduledPeriod;
  
  @HiveField(12)
  final String? scheduledString;
  
  @HiveField(13)
  final Reference? location;
  
  @HiveField(14)
  final List<Reference>? performer;
  
  @HiveField(15)
  final dynamic product;
  
  @HiveField(16)
  final Quantity? dailyAmount;
  
  @HiveField(17)
  final Quantity? quantity;
  
  @HiveField(18)
  final String? description;

  const CarePlanDetail({
    this.kind,
    this.instantiatesCanonical,
    this.instantiatesUri,
    this.code,
    this.reasonCode,
    this.reasonReference,
    this.goal,
    this.status,
    this.statusReason,
    this.doNotPerform,
    this.scheduledTiming,
    this.scheduledPeriod,
    this.scheduledString,
    this.location,
    this.performer,
    this.product,
    this.dailyAmount,
    this.quantity,
    this.description,
  });

  factory CarePlanDetail.fromJson(Map<String, dynamic> json) => _$CarePlanDetailFromJson(json);
  Map<String, dynamic> toJson() => _$CarePlanDetailToJson(this);

  @override
  List<Object?> get props => [
    kind,
    instantiatesCanonical,
    instantiatesUri,
    code,
    reasonCode,
    reasonReference,
    goal,
    status,
    statusReason,
    doNotPerform,
    scheduledTiming,
    scheduledPeriod,
    scheduledString,
    location,
    performer,
    product,
    dailyAmount,
    quantity,
    description,
  ];
}

enum CarePlanType {
  @HiveField(0)
  anc,
  @HiveField(1)
  childImmunization,
  @HiveField(2)
  postnatalCare,
  @HiveField(3)
  familyPlanning,
  @HiveField(4)
  nutrition,
  @HiveField(5)
  generalHealth,
}
