import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'fhir_models.dart';
import 'patient.dart';
import 'encounter.dart';
import 'immunization.dart';
import 'observation.dart';
import 'care_plan.dart';

part 'bundle.g.dart';

@HiveType(typeId: 70)
@JsonSerializable()
class Bundle extends FhirResource {
  @HiveField(10)
  final String? type;
  
  @HiveField(11)
  final int? total;
  
  @HiveField(12)
  final List<BundleLink>? link;
  
  @HiveField(13)
  final List<BundleEntry>? entry;
  
  @HiveField(14)
  final Signature? signature;

  // Custom fields for ASHA/PHC workflow
  @HiveField(15)
  final String? patientId;
  
  @HiveField(16)
  final DateTime? exportDate;
  
  @HiveField(17)
  final String? exportedBy;
  
  @HiveField(18)
  final String? purpose; // ABDM exchange, backup, etc.
  
  @HiveField(19)
  final ConsentStatus consentStatus;
  
  @HiveField(20)
  final DateTime? consentDate;
  
  @HiveField(21)
  final String? consentGivenBy;

  const Bundle({
    required super.id,
    super.resourceType = 'Bundle',
    super.meta,
    super.extension,
    super.modifierExtension,
    this.type,
    this.total,
    this.link,
    this.entry,
    this.signature,
    this.patientId,
    this.exportDate,
    this.exportedBy,
    this.purpose,
    this.consentStatus = ConsentStatus.notGiven,
    this.consentDate,
    this.consentGivenBy,
  });

  factory Bundle.fromJson(Map<String, dynamic> json) => _$BundleFromJson(json);
  Map<String, dynamic> toJson() => _$BundleToJson(this);

  Bundle copyWith({
    String? id,
    String? resourceType,
    Meta? meta,
    List<Extension>? extension,
    List<Extension>? modifierExtension,
    String? type,
    int? total,
    List<BundleLink>? link,
    List<BundleEntry>? entry,
    Signature? signature,
    String? patientId,
    DateTime? exportDate,
    String? exportedBy,
    String? purpose,
    ConsentStatus? consentStatus,
    DateTime? consentDate,
    String? consentGivenBy,
  }) {
    return Bundle(
      id: id ?? this.id,
      resourceType: resourceType ?? this.resourceType,
      meta: meta ?? this.meta,
      extension: extension ?? this.extension,
      modifierExtension: modifierExtension ?? this.modifierExtension,
      type: type ?? this.type,
      total: total ?? this.total,
      link: link ?? this.link,
      entry: entry ?? this.entry,
      signature: signature ?? this.signature,
      patientId: patientId ?? this.patientId,
      exportDate: exportDate ?? this.exportDate,
      exportedBy: exportedBy ?? this.exportedBy,
      purpose: purpose ?? this.purpose,
      consentStatus: consentStatus ?? this.consentStatus,
      consentDate: consentDate ?? this.consentDate,
      consentGivenBy: consentGivenBy ?? this.consentGivenBy,
    );
  }

  @override
  List<Object?> get props => [
    ...super.props,
    type,
    total,
    link,
    entry,
    signature,
    patientId,
    exportDate,
    exportedBy,
    purpose,
    consentStatus,
    consentDate,
    consentGivenBy,
  ];
}

@HiveType(typeId: 71)
@JsonSerializable()
class BundleLink extends Equatable {
  @HiveField(0)
  final String? relation;
  
  @HiveField(1)
  final String? url;

  const BundleLink({
    this.relation,
    this.url,
  });

  factory BundleLink.fromJson(Map<String, dynamic> json) => _$BundleLinkFromJson(json);
  Map<String, dynamic> toJson() => _$BundleLinkToJson(this);

  @override
  List<Object?> get props => [relation, url];
}

@HiveType(typeId: 72)
@JsonSerializable()
class BundleEntry extends Equatable {
  @HiveField(0)
  final List<BundleLink>? link;
  
  @HiveField(1)
  final String? fullUrl;
  
  @HiveField(2)
  final FhirResource? resource;
  
  @HiveField(3)
  final BundleSearch? search;
  
  @HiveField(4)
  final BundleRequest? request;
  
  @HiveField(5)
  final BundleResponse? response;

  const BundleEntry({
    this.link,
    this.fullUrl,
    this.resource,
    this.search,
    this.request,
    this.response,
  });

  factory BundleEntry.fromJson(Map<String, dynamic> json) => _$BundleEntryFromJson(json);
  Map<String, dynamic> toJson() => _$BundleEntryToJson(this);

  @override
  List<Object?> get props => [link, fullUrl, resource, search, request, response];
}

@HiveType(typeId: 73)
@JsonSerializable()
class BundleSearch extends Equatable {
  @HiveField(0)
  final String? mode;
  
  @HiveField(1)
  final double? score;

  const BundleSearch({
    this.mode,
    this.score,
  });

  factory BundleSearch.fromJson(Map<String, dynamic> json) => _$BundleSearchFromJson(json);
  Map<String, dynamic> toJson() => _$BundleSearchToJson(this);

  @override
  List<Object?> get props => [mode, score];
}

@HiveType(typeId: 74)
@JsonSerializable()
class BundleRequest extends Equatable {
  @HiveField(0)
  final String? method;
  
  @HiveField(1)
  final String? url;
  
  @HiveField(2)
  final String? ifNoneMatch;
  
  @HiveField(3)
  final DateTime? ifModifiedSince;
  
  @HiveField(4)
  final String? ifMatch;
  
  @HiveField(5)
  final String? ifNoneExist;

  const BundleRequest({
    this.method,
    this.url,
    this.ifNoneMatch,
    this.ifModifiedSince,
    this.ifMatch,
    this.ifNoneExist,
  });

  factory BundleRequest.fromJson(Map<String, dynamic> json) => _$BundleRequestFromJson(json);
  Map<String, dynamic> toJson() => _$BundleRequestToJson(this);

  @override
  List<Object?> get props => [method, url, ifNoneMatch, ifModifiedSince, ifMatch, ifNoneExist];
}

@HiveType(typeId: 75)
@JsonSerializable()
class BundleResponse extends Equatable {
  @HiveField(0)
  final String? status;
  
  @HiveField(1)
  final String? location;
  
  @HiveField(2)
  final String? etag;
  
  @HiveField(3)
  final DateTime? lastModified;
  
  @HiveField(4)
  final FhirResource? outcome;

  const BundleResponse({
    this.status,
    this.location,
    this.etag,
    this.lastModified,
    this.outcome,
  });

  factory BundleResponse.fromJson(Map<String, dynamic> json) => _$BundleResponseFromJson(json);
  Map<String, dynamic> toJson() => _$BundleResponseToJson(this);

  @override
  List<Object?> get props => [status, location, etag, lastModified, outcome];
}

@HiveType(typeId: 76)
@JsonSerializable()
class Signature extends Equatable {
  @HiveField(0)
  final List<Coding>? type;
  
  @HiveField(1)
  final DateTime? when;
  
  @HiveField(2)
  final Reference? who;
  
  @HiveField(3)
  final Reference? onBehalfOf;
  
  @HiveField(4)
  final String? targetFormat;
  
  @HiveField(5)
  final String? sigFormat;
  
  @HiveField(6)
  final String? data;

  const Signature({
    this.type,
    this.when,
    this.who,
    this.onBehalfOf,
    this.targetFormat,
    this.sigFormat,
    this.data,
  });

  factory Signature.fromJson(Map<String, dynamic> json) => _$SignatureFromJson(json);
  Map<String, dynamic> toJson() => _$SignatureToJson(this);

  @override
  List<Object?> get props => [type, when, who, onBehalfOf, targetFormat, sigFormat, data];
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
