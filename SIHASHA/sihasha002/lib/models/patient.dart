import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'fhir_models.dart';

part 'patient.g.dart';

@HiveType(typeId: 20)
@JsonSerializable()
class Patient extends FhirResource {
  @HiveField(10)
  final List<Identifier>? identifier;
  
  @HiveField(11)
  final bool? active;
  
  @HiveField(12)
  final List<HumanName>? name;
  
  @HiveField(13)
  final List<ContactPoint>? telecom;
  
  @HiveField(14)
  final String? gender;
  
  @HiveField(15)
  final DateTime? birthDate;
  
  @HiveField(16)
  final bool? deceasedBoolean;
  
  @HiveField(17)
  final DateTime? deceasedDateTime;
  
  @HiveField(18)
  final List<Address>? address;
  
  @HiveField(19)
  final CodeableConcept? maritalStatus;
  
  @HiveField(20)
  final List<PatientContact>? contact;
  
  @HiveField(21)
  final List<PatientCommunication>? communication;
  
  @HiveField(22)
  final List<Reference>? generalPractitioner;
  
  @HiveField(23)
  final Reference? managingOrganization;
  
  @HiveField(24)
  final List<PatientLink>? link;

  // Custom fields for ASHA/PHC workflow
  @HiveField(25)
  final String? abhaId;
  
  @HiveField(26)
  final String? abhaNumber;
  
  @HiveField(27)
  final String? householdId;
  
  @HiveField(28)
  final String? village;
  
  @HiveField(29)
  final String? ward;
  
  @HiveField(30)
  final String? ashaWorkerId;
  
  @HiveField(31)
  final String? phcId;
  
  @HiveField(32)
  final String? photoUrl;
  
  @HiveField(33)
  final List<String>? medicalHistory;
  
  @HiveField(34)
  final DateTime? createdAt;
  
  @HiveField(35)
  final DateTime? updatedAt;
  
  @HiveField(36)
  final String? createdBy;
  
  @HiveField(37)
  final String? updatedBy;
  
  @HiveField(38)
  final SyncStatus syncStatus;

  const Patient({
    required super.id,
    super.resourceType = 'Patient',
    super.meta,
    super.extension,
    super.modifierExtension,
    this.identifier,
    this.active,
    this.name,
    this.telecom,
    this.gender,
    this.birthDate,
    this.deceasedBoolean,
    this.deceasedDateTime,
    this.address,
    this.maritalStatus,
    this.contact,
    this.communication,
    this.generalPractitioner,
    this.managingOrganization,
    this.link,
    this.abhaId,
    this.abhaNumber,
    this.householdId,
    this.village,
    this.ward,
    this.ashaWorkerId,
    this.phcId,
    this.photoUrl,
    this.medicalHistory,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.syncStatus = SyncStatus.pending,
  });

  factory Patient.fromJson(Map<String, dynamic> json) => _$PatientFromJson(json);
  Map<String, dynamic> toJson() => _$PatientToJson(this);

  Patient copyWith({
    String? id,
    String? resourceType,
    Meta? meta,
    List<Extension>? extension,
    List<Extension>? modifierExtension,
    List<Identifier>? identifier,
    bool? active,
    List<HumanName>? name,
    List<ContactPoint>? telecom,
    String? gender,
    DateTime? birthDate,
    bool? deceasedBoolean,
    DateTime? deceasedDateTime,
    List<Address>? address,
    CodeableConcept? maritalStatus,
    List<PatientContact>? contact,
    List<PatientCommunication>? communication,
    List<Reference>? generalPractitioner,
    Reference? managingOrganization,
    List<PatientLink>? link,
    String? abhaId,
    String? abhaNumber,
    String? householdId,
    String? village,
    String? ward,
    String? ashaWorkerId,
    String? phcId,
    String? photoUrl,
    List<String>? medicalHistory,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    SyncStatus? syncStatus,
  }) {
    return Patient(
      id: id ?? this.id,
      resourceType: resourceType ?? this.resourceType,
      meta: meta ?? this.meta,
      extension: extension ?? this.extension,
      modifierExtension: modifierExtension ?? this.modifierExtension,
      identifier: identifier ?? this.identifier,
      active: active ?? this.active,
      name: name ?? this.name,
      telecom: telecom ?? this.telecom,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      deceasedBoolean: deceasedBoolean ?? this.deceasedBoolean,
      deceasedDateTime: deceasedDateTime ?? this.deceasedDateTime,
      address: address ?? this.address,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      contact: contact ?? this.contact,
      communication: communication ?? this.communication,
      generalPractitioner: generalPractitioner ?? this.generalPractitioner,
      managingOrganization: managingOrganization ?? this.managingOrganization,
      link: link ?? this.link,
      abhaId: abhaId ?? this.abhaId,
      abhaNumber: abhaNumber ?? this.abhaNumber,
      householdId: householdId ?? this.householdId,
      village: village ?? this.village,
      ward: ward ?? this.ward,
      ashaWorkerId: ashaWorkerId ?? this.ashaWorkerId,
      phcId: phcId ?? this.phcId,
      photoUrl: photoUrl ?? this.photoUrl,
      medicalHistory: medicalHistory ?? this.medicalHistory,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  // Helper methods
  String get fullName {
    if (name?.isEmpty ?? true) return 'Unknown';
    final primaryName = name!.first;
    final given = primaryName.given?.join(' ') ?? '';
    final family = primaryName.family ?? '';
    return '$given $family'.trim();
  }

  String get primaryPhone {
    final phone = telecom?.firstWhere(
      (t) => t.system == 'phone',
      orElse: () => telecom?.first ?? const ContactPoint(),
    );
    return phone?.value ?? '';
  }

  String get primaryAddress {
    if (address?.isEmpty ?? true) return 'No address';
    final primaryAddress = address!.first;
    final line = primaryAddress.line?.join(', ') ?? '';
    final city = primaryAddress.city ?? '';
    final state = primaryAddress.state ?? '';
    return '$line, $city, $state'.trim();
  }

  int? get age {
    if (birthDate == null) return null;
    final now = DateTime.now();
    int age = now.year - birthDate!.year;
    if (now.month < birthDate!.month || 
        (now.month == birthDate!.month && now.day < birthDate!.day)) {
      age--;
    }
    return age;
  }

  @override
  List<Object?> get props => [
    ...super.props,
    identifier,
    active,
    name,
    telecom,
    gender,
    birthDate,
    deceasedBoolean,
    deceasedDateTime,
    address,
    maritalStatus,
    contact,
    communication,
    generalPractitioner,
    managingOrganization,
    link,
    abhaId,
    abhaNumber,
    householdId,
    village,
    ward,
    ashaWorkerId,
    phcId,
    photoUrl,
    medicalHistory,
    createdAt,
    updatedAt,
    createdBy,
    updatedBy,
    syncStatus,
  ];
}

@HiveType(typeId: 21)
@JsonSerializable()
class PatientContact extends Equatable {
  @HiveField(0)
  final CodeableConcept? relationship;
  
  @HiveField(1)
  final HumanName? name;
  
  @HiveField(2)
  final List<ContactPoint>? telecom;
  
  @HiveField(3)
  final Address? address;
  
  @HiveField(4)
  final String? gender;
  
  @HiveField(5)
  final Reference? organization;
  
  @HiveField(6)
  final Period? period;

  const PatientContact({
    this.relationship,
    this.name,
    this.telecom,
    this.address,
    this.gender,
    this.organization,
    this.period,
  });

  factory PatientContact.fromJson(Map<String, dynamic> json) => _$PatientContactFromJson(json);
  Map<String, dynamic> toJson() => _$PatientContactToJson(this);

  @override
  List<Object?> get props => [relationship, name, telecom, address, gender, organization, period];
}

@HiveType(typeId: 22)
@JsonSerializable()
class PatientCommunication extends Equatable {
  @HiveField(0)
  final CodeableConcept? language;
  
  @HiveField(1)
  final bool? preferred;

  const PatientCommunication({
    this.language,
    this.preferred,
  });

  factory PatientCommunication.fromJson(Map<String, dynamic> json) => _$PatientCommunicationFromJson(json);
  Map<String, dynamic> toJson() => _$PatientCommunicationToJson(this);

  @override
  List<Object?> get props => [language, preferred];
}

@HiveType(typeId: 23)
@JsonSerializable()
class PatientLink extends Equatable {
  @HiveField(0)
  final Reference? other;
  
  @HiveField(1)
  final String? type;

  const PatientLink({
    this.other,
    this.type,
  });

  factory PatientLink.fromJson(Map<String, dynamic> json) => _$PatientLinkFromJson(json);
  Map<String, dynamic> toJson() => _$PatientLinkToJson(this);

  @override
  List<Object?> get props => [other, type];
}

enum SyncStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  syncing,
  @HiveField(2)
  synced,
  @HiveField(3)
  failed,
  @HiveField(4)
  conflict,
}
