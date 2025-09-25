import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'fhir_models.g.dart';

// FHIR R4 Base Resource
@HiveType(typeId: 0)
@JsonSerializable()
class FhirResource extends Equatable {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String resourceType;
  
  @HiveField(2)
  final Meta? meta;
  
  @HiveField(3)
  final List<Extension>? extension;
  
  @HiveField(4)
  final List<Extension>? modifierExtension;

  const FhirResource({
    required this.id,
    required this.resourceType,
    this.meta,
    this.extension,
    this.modifierExtension,
  });

  factory FhirResource.fromJson(Map<String, dynamic> json) => _$FhirResourceFromJson(json);
  Map<String, dynamic> toJson() => _$FhirResourceToJson(this);

  @override
  List<Object?> get props => [id, resourceType, meta, extension, modifierExtension];
}

// FHIR Meta
@HiveType(typeId: 1)
@JsonSerializable()
class Meta extends Equatable {
  @HiveField(0)
  final String? versionId;
  
  @HiveField(1)
  final DateTime? lastUpdated;
  
  @HiveField(2)
  final String? source;
  
  @HiveField(3)
  final List<String>? profile;
  
  @HiveField(4)
  final List<Coding>? security;
  
  @HiveField(5)
  final List<Coding>? tag;

  const Meta({
    this.versionId,
    this.lastUpdated,
    this.source,
    this.profile,
    this.security,
    this.tag,
  });

  factory Meta.fromJson(Map<String, dynamic> json) => _$MetaFromJson(json);
  Map<String, dynamic> toJson() => _$MetaToJson(this);

  @override
  List<Object?> get props => [versionId, lastUpdated, source, profile, security, tag];
}

// FHIR Coding
@HiveType(typeId: 2)
@JsonSerializable()
class Coding extends Equatable {
  @HiveField(0)
  final String? system;
  
  @HiveField(1)
  final String? version;
  
  @HiveField(2)
  final String? code;
  
  @HiveField(3)
  final String? display;
  
  @HiveField(4)
  final bool? userSelected;

  const Coding({
    this.system,
    this.version,
    this.code,
    this.display,
    this.userSelected,
  });

  factory Coding.fromJson(Map<String, dynamic> json) => _$CodingFromJson(json);
  Map<String, dynamic> toJson() => _$CodingToJson(this);

  @override
  List<Object?> get props => [system, version, code, display, userSelected];
}

// FHIR CodeableConcept
@HiveType(typeId: 3)
@JsonSerializable()
class CodeableConcept extends Equatable {
  @HiveField(0)
  final List<Coding>? coding;
  
  @HiveField(1)
  final String? text;

  const CodeableConcept({
    this.coding,
    this.text,
  });

  factory CodeableConcept.fromJson(Map<String, dynamic> json) => _$CodeableConceptFromJson(json);
  Map<String, dynamic> toJson() => _$CodeableConceptToJson(this);

  @override
  List<Object?> get props => [coding, text];
}

// FHIR Extension
@HiveType(typeId: 4)
@JsonSerializable()
class Extension extends Equatable {
  @HiveField(0)
  final String url;
  
  @HiveField(1)
  final dynamic value;

  const Extension({
    required this.url,
    this.value,
  });

  factory Extension.fromJson(Map<String, dynamic> json) => _$ExtensionFromJson(json);
  Map<String, dynamic> toJson() => _$ExtensionToJson(this);

  @override
  List<Object?> get props => [url, value];
}

// FHIR Identifier
@HiveType(typeId: 5)
@JsonSerializable()
class Identifier extends Equatable {
  @HiveField(0)
  final String? use;
  
  @HiveField(1)
  final CodeableConcept? type;
  
  @HiveField(2)
  final String? system;
  
  @HiveField(3)
  final String? value;
  
  @HiveField(4)
  final Period? period;
  
  @HiveField(5)
  final Reference? assigner;

  const Identifier({
    this.use,
    this.type,
    this.system,
    this.value,
    this.period,
    this.assigner,
  });

  factory Identifier.fromJson(Map<String, dynamic> json) => _$IdentifierFromJson(json);
  Map<String, dynamic> toJson() => _$IdentifierToJson(this);

  @override
  List<Object?> get props => [use, type, system, value, period, assigner];
}

// FHIR Reference
@HiveType(typeId: 6)
@JsonSerializable()
class Reference extends Equatable {
  @HiveField(0)
  final String? reference;
  
  @HiveField(1)
  final String? type;
  
  @HiveField(2)
  final Identifier? identifier;
  
  @HiveField(3)
  final String? display;

  const Reference({
    this.reference,
    this.type,
    this.identifier,
    this.display,
  });

  factory Reference.fromJson(Map<String, dynamic> json) => _$ReferenceFromJson(json);
  Map<String, dynamic> toJson() => _$ReferenceToJson(this);

  @override
  List<Object?> get props => [reference, type, identifier, display];
}

// FHIR Period
@HiveType(typeId: 7)
@JsonSerializable()
class Period extends Equatable {
  @HiveField(0)
  final DateTime? start;
  
  @HiveField(1)
  final DateTime? end;

  const Period({
    this.start,
    this.end,
  });

  factory Period.fromJson(Map<String, dynamic> json) => _$PeriodFromJson(json);
  Map<String, dynamic> toJson() => _$PeriodToJson(this);

  @override
  List<Object?> get props => [start, end];
}

// FHIR HumanName
@HiveType(typeId: 8)
@JsonSerializable()
class HumanName extends Equatable {
  @HiveField(0)
  final String? use;
  
  @HiveField(1)
  final String? text;
  
  @HiveField(2)
  final String? family;
  
  @HiveField(3)
  final List<String>? given;
  
  @HiveField(4)
  final List<String>? prefix;
  
  @HiveField(5)
  final List<String>? suffix;
  
  @HiveField(6)
  final Period? period;

  const HumanName({
    this.use,
    this.text,
    this.family,
    this.given,
    this.prefix,
    this.suffix,
    this.period,
  });

  factory HumanName.fromJson(Map<String, dynamic> json) => _$HumanNameFromJson(json);
  Map<String, dynamic> toJson() => _$HumanNameToJson(this);

  @override
  List<Object?> get props => [use, text, family, given, prefix, suffix, period];
}

// FHIR ContactPoint
@HiveType(typeId: 9)
@JsonSerializable()
class ContactPoint extends Equatable {
  @HiveField(0)
  final String? system;
  
  @HiveField(1)
  final String? value;
  
  @HiveField(2)
  final String? use;
  
  @HiveField(3)
  final int? rank;
  
  @HiveField(4)
  final Period? period;

  const ContactPoint({
    this.system,
    this.value,
    this.use,
    this.rank,
    this.period,
  });

  factory ContactPoint.fromJson(Map<String, dynamic> json) => _$ContactPointFromJson(json);
  Map<String, dynamic> toJson() => _$ContactPointToJson(this);

  @override
  List<Object?> get props => [system, value, use, rank, period];
}

// FHIR Address
@HiveType(typeId: 10)
@JsonSerializable()
class Address extends Equatable {
  @HiveField(0)
  final String? use;
  
  @HiveField(1)
  final String? type;
  
  @HiveField(2)
  final String? text;
  
  @HiveField(3)
  final List<String>? line;
  
  @HiveField(4)
  final String? city;
  
  @HiveField(5)
  final String? district;
  
  @HiveField(6)
  final String? state;
  
  @HiveField(7)
  final String? postalCode;
  
  @HiveField(8)
  final String? country;
  
  @HiveField(9)
  final Period? period;

  const Address({
    this.use,
    this.type,
    this.text,
    this.line,
    this.city,
    this.district,
    this.state,
    this.postalCode,
    this.country,
    this.period,
  });

  factory Address.fromJson(Map<String, dynamic> json) => _$AddressFromJson(json);
  Map<String, dynamic> toJson() => _$AddressToJson(this);

  @override
  List<Object?> get props => [use, type, text, line, city, district, state, postalCode, country, period];
}

// FHIR Quantity
@HiveType(typeId: 11)
@JsonSerializable()
class Quantity extends Equatable {
  @HiveField(0)
  final double? value;
  
  @HiveField(1)
  final String? unit;
  
  @HiveField(2)
  final String? system;
  
  @HiveField(3)
  final String? code;

  const Quantity({
    this.value,
    this.unit,
    this.system,
    this.code,
  });

  factory Quantity.fromJson(Map<String, dynamic> json) => _$QuantityFromJson(json);
  Map<String, dynamic> toJson() => _$QuantityToJson(this);

  @override
  List<Object?> get props => [value, unit, system, code];
}

// FHIR DateTime
@HiveType(typeId: 12)
@JsonSerializable()
class FhirDateTime extends Equatable {
  @HiveField(0)
  final DateTime? value;

  const FhirDateTime({this.value});

  factory FhirDateTime.fromJson(Map<String, dynamic> json) => _$FhirDateTimeFromJson(json);
  Map<String, dynamic> toJson() => _$FhirDateTimeToJson(this);

  @override
  List<Object?> get props => [value];
}
