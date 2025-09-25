import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'fhir_models.dart';
import 'patient.dart';

part 'observation.g.dart';

@HiveType(typeId: 50)
@JsonSerializable()
class Observation extends FhirResource {
  @HiveField(10)
  final List<Identifier>? identifier;
  
  @HiveField(11)
  final List<Reference>? basedOn;
  
  @HiveField(12)
  final List<Reference>? partOf;
  
  @HiveField(13)
  final String? status;
  
  @HiveField(14)
  final List<CodeableConcept>? category;
  
  @HiveField(15)
  final CodeableConcept? code;
  
  @HiveField(16)
  final Reference? subject;
  
  @HiveField(17)
  final List<Reference>? focus;
  
  @HiveField(18)
  final Reference? encounter;
  
  @HiveField(19)
  final DateTime? effectiveDateTime;
  
  @HiveField(20)
  final Period? effectivePeriod;
  
  @HiveField(21)
  final Timing? effectiveTiming;
  
  @HiveField(22)
  final DateTime? effectiveInstant;
  
  @HiveField(23)
  final DateTime? issued;
  
  @HiveField(24)
  final List<Reference>? performer;
  
  @HiveField(25)
  final dynamic value;
  
  @HiveField(26)
  final CodeableConcept? dataAbsentReason;
  
  @HiveField(27)
  final List<CodeableConcept>? interpretation;
  
  @HiveField(28)
  final List<Annotation>? note;
  
  @HiveField(29)
  final CodeableConcept? bodySite;
  
  @HiveField(30)
  final CodeableConcept? method;
  
  @HiveField(31)
  final Reference? specimen;
  
  @HiveField(32)
  final Reference? device;
  
  @HiveField(33)
  final List<ObservationReferenceRange>? referenceRange;
  
  @HiveField(34)
  final List<Reference>? hasMember;
  
  @HiveField(35)
  final List<Reference>? derivedFrom;
  
  @HiveField(36)
  final List<ObservationComponent>? component;

  // Custom fields for ASHA/PHC workflow
  @HiveField(37)
  final String? observationType; // VitalSign, Symptom, Finding, etc.
  
  @HiveField(38)
  final String? valueString;
  
  @HiveField(39)
  final double? valueNumber;
  
  @HiveField(40)
  final bool? valueBoolean;
  
  @HiveField(41)
  final String? unit;
  
  @HiveField(42)
  final String? ashaWorkerId;
  
  @HiveField(43)
  final String? phcId;
  
  @HiveField(44)
  final String? village;
  
  @HiveField(45)
  final String? ward;
  
  @HiveField(46)
  final DateTime? createdAt;
  
  @HiveField(47)
  final DateTime? updatedAt;
  
  @HiveField(48)
  final String? createdBy;
  
  @HiveField(49)
  final String? updatedBy;
  
  @HiveField(50)
  final SyncStatus syncStatus;

  const Observation({
    required super.id,
    super.resourceType = 'Observation',
    super.meta,
    super.extension,
    super.modifierExtension,
    this.identifier,
    this.basedOn,
    this.partOf,
    this.status,
    this.category,
    this.code,
    this.subject,
    this.focus,
    this.encounter,
    this.effectiveDateTime,
    this.effectivePeriod,
    this.effectiveTiming,
    this.effectiveInstant,
    this.issued,
    this.performer,
    this.value,
    this.dataAbsentReason,
    this.interpretation,
    this.note,
    this.bodySite,
    this.method,
    this.specimen,
    this.device,
    this.referenceRange,
    this.hasMember,
    this.derivedFrom,
    this.component,
    this.observationType,
    this.valueString,
    this.valueNumber,
    this.valueBoolean,
    this.unit,
    this.ashaWorkerId,
    this.phcId,
    this.village,
    this.ward,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.syncStatus = SyncStatus.pending,
  });

  factory Observation.fromJson(Map<String, dynamic> json) => _$ObservationFromJson(json);
  Map<String, dynamic> toJson() => _$ObservationToJson(this);

  Observation copyWith({
    String? id,
    String? resourceType,
    Meta? meta,
    List<Extension>? extension,
    List<Extension>? modifierExtension,
    List<Identifier>? identifier,
    List<Reference>? basedOn,
    List<Reference>? partOf,
    String? status,
    List<CodeableConcept>? category,
    CodeableConcept? code,
    Reference? subject,
    List<Reference>? focus,
    Reference? encounter,
    DateTime? effectiveDateTime,
    Period? effectivePeriod,
    Timing? effectiveTiming,
    DateTime? effectiveInstant,
    DateTime? issued,
    List<Reference>? performer,
    dynamic value,
    CodeableConcept? dataAbsentReason,
    List<CodeableConcept>? interpretation,
    List<Annotation>? note,
    CodeableConcept? bodySite,
    CodeableConcept? method,
    Reference? specimen,
    Reference? device,
    List<ObservationReferenceRange>? referenceRange,
    List<Reference>? hasMember,
    List<Reference>? derivedFrom,
    List<ObservationComponent>? component,
    String? observationType,
    String? valueString,
    double? valueNumber,
    bool? valueBoolean,
    String? unit,
    String? ashaWorkerId,
    String? phcId,
    String? village,
    String? ward,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    SyncStatus? syncStatus,
  }) {
    return Observation(
      id: id ?? this.id,
      resourceType: resourceType ?? this.resourceType,
      meta: meta ?? this.meta,
      extension: extension ?? this.extension,
      modifierExtension: modifierExtension ?? this.modifierExtension,
      identifier: identifier ?? this.identifier,
      basedOn: basedOn ?? this.basedOn,
      partOf: partOf ?? this.partOf,
      status: status ?? this.status,
      category: category ?? this.category,
      code: code ?? this.code,
      subject: subject ?? this.subject,
      focus: focus ?? this.focus,
      encounter: encounter ?? this.encounter,
      effectiveDateTime: effectiveDateTime ?? this.effectiveDateTime,
      effectivePeriod: effectivePeriod ?? this.effectivePeriod,
      effectiveTiming: effectiveTiming ?? this.effectiveTiming,
      effectiveInstant: effectiveInstant ?? this.effectiveInstant,
      issued: issued ?? this.issued,
      performer: performer ?? this.performer,
      value: value ?? this.value,
      dataAbsentReason: dataAbsentReason ?? this.dataAbsentReason,
      interpretation: interpretation ?? this.interpretation,
      note: note ?? this.note,
      bodySite: bodySite ?? this.bodySite,
      method: method ?? this.method,
      specimen: specimen ?? this.specimen,
      device: device ?? this.device,
      referenceRange: referenceRange ?? this.referenceRange,
      hasMember: hasMember ?? this.hasMember,
      derivedFrom: derivedFrom ?? this.derivedFrom,
      component: component ?? this.component,
      observationType: observationType ?? this.observationType,
      valueString: valueString ?? this.valueString,
      valueNumber: valueNumber ?? this.valueNumber,
      valueBoolean: valueBoolean ?? this.valueBoolean,
      unit: unit ?? this.unit,
      ashaWorkerId: ashaWorkerId ?? this.ashaWorkerId,
      phcId: phcId ?? this.phcId,
      village: village ?? this.village,
      ward: ward ?? this.ward,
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
    basedOn,
    partOf,
    status,
    category,
    code,
    subject,
    focus,
    encounter,
    effectiveDateTime,
    effectivePeriod,
    effectiveTiming,
    effectiveInstant,
    issued,
    performer,
    value,
    dataAbsentReason,
    interpretation,
    note,
    bodySite,
    method,
    specimen,
    device,
    referenceRange,
    hasMember,
    derivedFrom,
    component,
    observationType,
    valueString,
    valueNumber,
    valueBoolean,
    unit,
    ashaWorkerId,
    phcId,
    village,
    ward,
    createdAt,
    updatedAt,
    createdBy,
    updatedBy,
    syncStatus,
  ];
}

@HiveType(typeId: 51)
@JsonSerializable()
class Timing extends Equatable {
  @HiveField(0)
  final List<DateTime>? event;
  
  @HiveField(1)
  final Repeat? repeat;
  
  @HiveField(2)
  final CodeableConcept? code;

  const Timing({
    this.event,
    this.repeat,
    this.code,
  });

  factory Timing.fromJson(Map<String, dynamic> json) => _$TimingFromJson(json);
  Map<String, dynamic> toJson() => _$TimingToJson(this);

  @override
  List<Object?> get props => [event, repeat, code];
}

@HiveType(typeId: 52)
@JsonSerializable()
class Repeat extends Equatable {
  @HiveField(0)
  final Duration? boundsDuration;
  
  @HiveField(1)
  final Range? boundsRange;
  
  @HiveField(2)
  final Period? boundsPeriod;
  
  @HiveField(3)
  final int? count;
  
  @HiveField(4)
  final int? countMax;
  
  @HiveField(5)
  final double? duration;
  
  @HiveField(6)
  final double? durationMax;
  
  @HiveField(7)
  final String? durationUnit;
  
  @HiveField(8)
  final int? frequency;
  
  @HiveField(9)
  final int? frequencyMax;
  
  @HiveField(10)
  final double? period;
  
  @HiveField(11)
  final double? periodMax;
  
  @HiveField(12)
  final String? periodUnit;
  
  @HiveField(13)
  final String? dayOfWeek;
  
  @HiveField(14)
  final List<int>? timeOfDay;
  
  @HiveField(15)
  final String? when;
  
  @HiveField(16)
  final int? offset;

  const Repeat({
    this.boundsDuration,
    this.boundsRange,
    this.boundsPeriod,
    this.count,
    this.countMax,
    this.duration,
    this.durationMax,
    this.durationUnit,
    this.frequency,
    this.frequencyMax,
    this.period,
    this.periodMax,
    this.periodUnit,
    this.dayOfWeek,
    this.timeOfDay,
    this.when,
    this.offset,
  });

  factory Repeat.fromJson(Map<String, dynamic> json) => _$RepeatFromJson(json);
  Map<String, dynamic> toJson() => _$RepeatToJson(this);

  @override
  List<Object?> get props => [
    boundsDuration,
    boundsRange,
    boundsPeriod,
    count,
    countMax,
    duration,
    durationMax,
    durationUnit,
    frequency,
    frequencyMax,
    period,
    periodMax,
    periodUnit,
    dayOfWeek,
    timeOfDay,
    when,
    offset,
  ];
}

@HiveType(typeId: 53)
@JsonSerializable()
class Range extends Equatable {
  @HiveField(0)
  final Quantity? low;
  
  @HiveField(1)
  final Quantity? high;

  const Range({
    this.low,
    this.high,
  });

  factory Range.fromJson(Map<String, dynamic> json) => _$RangeFromJson(json);
  Map<String, dynamic> toJson() => _$RangeToJson(this);

  @override
  List<Object?> get props => [low, high];
}

@HiveType(typeId: 54)
@JsonSerializable()
class Annotation extends Equatable {
  @HiveField(0)
  final Reference? authorReference;
  
  @HiveField(1)
  final String? authorString;
  
  @HiveField(2)
  final DateTime? time;
  
  @HiveField(3)
  final String? text;

  const Annotation({
    this.authorReference,
    this.authorString,
    this.time,
    this.text,
  });

  factory Annotation.fromJson(Map<String, dynamic> json) => _$AnnotationFromJson(json);
  Map<String, dynamic> toJson() => _$AnnotationToJson(this);

  @override
  List<Object?> get props => [authorReference, authorString, time, text];
}

@HiveType(typeId: 55)
@JsonSerializable()
class ObservationReferenceRange extends Equatable {
  @HiveField(0)
  final Quantity? low;
  
  @HiveField(1)
  final Quantity? high;
  
  @HiveField(2)
  final CodeableConcept? type;
  
  @HiveField(3)
  final List<CodeableConcept>? appliesTo;
  
  @HiveField(4)
  final Range? age;
  
  @HiveField(5)
  final String? text;

  const ObservationReferenceRange({
    this.low,
    this.high,
    this.type,
    this.appliesTo,
    this.age,
    this.text,
  });

  factory ObservationReferenceRange.fromJson(Map<String, dynamic> json) => _$ObservationReferenceRangeFromJson(json);
  Map<String, dynamic> toJson() => _$ObservationReferenceRangeToJson(this);

  @override
  List<Object?> get props => [low, high, type, appliesTo, age, text];
}

@HiveType(typeId: 56)
@JsonSerializable()
class ObservationComponent extends Equatable {
  @HiveField(0)
  final CodeableConcept? code;
  
  @HiveField(1)
  final dynamic value;
  
  @HiveField(2)
  final CodeableConcept? dataAbsentReason;
  
  @HiveField(3)
  final List<CodeableConcept>? interpretation;
  
  @HiveField(4)
  final List<ObservationReferenceRange>? referenceRange;

  const ObservationComponent({
    this.code,
    this.value,
    this.dataAbsentReason,
    this.interpretation,
    this.referenceRange,
  });

  factory ObservationComponent.fromJson(Map<String, dynamic> json) => _$ObservationComponentFromJson(json);
  Map<String, dynamic> toJson() => _$ObservationComponentToJson(this);

  @override
  List<Object?> get props => [code, value, dataAbsentReason, interpretation, referenceRange];
}
