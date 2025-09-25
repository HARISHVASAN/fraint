import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import 'hive_store.dart';

class FhirService {
  static final FhirService _instance = FhirService._internal();
  factory FhirService() => _instance;
  FhirService._internal();

  static final Uuid _uuid = const Uuid();

  Future<Bundle> createPatientBundle(String patientId, {
    String? purpose,
    ConsentStatus? consentStatus,
    String? exportedBy,
  }) async {
    final patient = HiveStore.getPatient(patientId);
    if (patient == null) {
      throw Exception('Patient not found: $patientId');
    }

    final bundleId = _uuid.v4();
    final now = DateTime.now();

    // Create bundle
    final bundle = Bundle(
      id: bundleId,
      type: 'collection',
      total: 0,
      patientId: patientId,
      exportDate: now,
      exportedBy: exportedBy,
      purpose: purpose ?? 'patient_data_export',
      consentStatus: consentStatus ?? ConsentStatus.notGiven,
    );

    final entries = <BundleEntry>[];

    // Add patient resource
    entries.add(BundleEntry(
      fullUrl: 'Patient/$patientId',
      resource: patient,
    ));

    // Add encounters
    final encounters = HiveStore.getEncountersByPatient(patientId);
    for (final encounter in encounters) {
      entries.add(BundleEntry(
        fullUrl: 'Encounter/${encounter.id}',
        resource: encounter,
      ));
    }

    // Add immunizations
    final immunizations = HiveStore.getImmunizationsByPatient(patientId);
    for (final immunization in immunizations) {
      entries.add(BundleEntry(
        fullUrl: 'Immunization/${immunization.id}',
        resource: immunization,
      ));
    }

    // Add observations
    final observations = HiveStore.getObservationsByPatient(patientId);
    for (final observation in observations) {
      entries.add(BundleEntry(
        fullUrl: 'Observation/${observation.id}',
        resource: observation,
      ));
    }

    // Add care plans
    final carePlans = HiveStore.getCarePlansByPatient(patientId);
    for (final carePlan in carePlans) {
      entries.add(BundleEntry(
        fullUrl: 'CarePlan/${carePlan.id}',
        resource: carePlan,
      ));
    }

    // Add consent records
    final consents = HiveStore.getConsentsByPatient(patientId);
    for (final consent in consents) {
      entries.add(BundleEntry(
        fullUrl: 'ConsentRecord/${consent.id}',
        resource: consent,
      ));
    }

    // Update bundle with entries
    final updatedBundle = bundle.copyWith(
      total: entries.length,
      entry: entries,
    );

    return updatedBundle;
  }

  Future<Bundle> createEncounterBundle(String encounterId, {
    String? purpose,
    ConsentStatus? consentStatus,
    String? exportedBy,
  }) async {
    final encounter = HiveStore.getEncounter(encounterId);
    if (encounter == null) {
      throw Exception('Encounter not found: $encounterId');
    }

    final bundleId = _uuid.v4();
    final now = DateTime.now();

    final bundle = Bundle(
      id: bundleId,
      type: 'collection',
      total: 0,
      exportDate: now,
      exportedBy: exportedBy,
      purpose: purpose ?? 'encounter_data_export',
      consentStatus: consentStatus ?? ConsentStatus.notGiven,
    );

    final entries = <BundleEntry>[];

    // Add encounter
    entries.add(BundleEntry(
      fullUrl: 'Encounter/$encounterId',
      resource: encounter,
    ));

    // Add patient if available
    final patientId = encounter.subject?.reference?.replaceFirst('Patient/', '');
    if (patientId != null) {
      final patient = HiveStore.getPatient(patientId);
      if (patient != null) {
        entries.add(BundleEntry(
          fullUrl: 'Patient/$patientId',
          resource: patient,
        ));
      }
    }

    // Add related observations
    final observations = HiveStore.getObservationsByEncounter(encounterId);
    for (final observation in observations) {
      entries.add(BundleEntry(
        fullUrl: 'Observation/${observation.id}',
        resource: observation,
      ));
    }

    final updatedBundle = bundle.copyWith(
      total: entries.length,
      entry: entries,
    );

    return updatedBundle;
  }

  Future<Bundle> createImmunizationBundle(String immunizationId, {
    String? purpose,
    ConsentStatus? consentStatus,
    String? exportedBy,
  }) async {
    final immunization = HiveStore.getImmunization(immunizationId);
    if (immunization == null) {
      throw Exception('Immunization not found: $immunizationId');
    }

    final bundleId = _uuid.v4();
    final now = DateTime.now();

    final bundle = Bundle(
      id: bundleId,
      type: 'collection',
      total: 0,
      exportDate: now,
      exportedBy: exportedBy,
      purpose: purpose ?? 'immunization_data_export',
      consentStatus: consentStatus ?? ConsentStatus.notGiven,
    );

    final entries = <BundleEntry>[];

    // Add immunization
    entries.add(BundleEntry(
      fullUrl: 'Immunization/$immunizationId',
      resource: immunization,
    ));

    // Add patient if available
    final patientId = immunization.patient?.reference?.replaceFirst('Patient/', '');
    if (patientId != null) {
      final patient = HiveStore.getPatient(patientId);
      if (patient != null) {
        entries.add(BundleEntry(
          fullUrl: 'Patient/$patientId',
          resource: patient,
        ));
      }
    }

    final updatedBundle = bundle.copyWith(
      total: entries.length,
      entry: entries,
    );

    return updatedBundle;
  }

  Future<Bundle> createVillageBundle(String village, {
    String? purpose,
    ConsentStatus? consentStatus,
    String? exportedBy,
  }) async {
    final bundleId = _uuid.v4();
    final now = DateTime.now();

    final bundle = Bundle(
      id: bundleId,
      type: 'collection',
      total: 0,
      exportDate: now,
      exportedBy: exportedBy,
      purpose: purpose ?? 'village_data_export',
      consentStatus: consentStatus ?? ConsentStatus.notGiven,
    );

    final entries = <BundleEntry>[];

    // Add all patients from village
    final patients = HiveStore.getPatientsByVillage(village);
    for (final patient in patients) {
      entries.add(BundleEntry(
        fullUrl: 'Patient/${patient.id}',
        resource: patient,
      ));

      // Add related resources for each patient
      final encounters = HiveStore.getEncountersByPatient(patient.id);
      for (final encounter in encounters) {
        entries.add(BundleEntry(
          fullUrl: 'Encounter/${encounter.id}',
          resource: encounter,
        ));
      }

      final immunizations = HiveStore.getImmunizationsByPatient(patient.id);
      for (final immunization in immunizations) {
        entries.add(BundleEntry(
          fullUrl: 'Immunization/${immunization.id}',
          resource: immunization,
        ));
      }
    }

    final updatedBundle = bundle.copyWith(
      total: entries.length,
      entry: entries,
    );

    return updatedBundle;
  }

  Future<Bundle> createAshaWorkerBundle(String ashaWorkerId, {
    String? purpose,
    ConsentStatus? consentStatus,
    String? exportedBy,
  }) async {
    final bundleId = _uuid.v4();
    final now = DateTime.now();

    final bundle = Bundle(
      id: bundleId,
      type: 'collection',
      total: 0,
      exportDate: now,
      exportedBy: exportedBy,
      purpose: purpose ?? 'asha_worker_data_export',
      consentStatus: consentStatus ?? ConsentStatus.notGiven,
    );

    final entries = <BundleEntry>[];

    // Add ASHA worker user
    final ashaWorker = HiveStore.getUser(ashaWorkerId);
    if (ashaWorker != null) {
      entries.add(BundleEntry(
        fullUrl: 'User/$ashaWorkerId',
        resource: ashaWorker,
      ));
    }

    // Add all patients under this ASHA worker
    final patients = HiveStore.getPatientsByAshaWorker(ashaWorkerId);
    for (final patient in patients) {
      entries.add(BundleEntry(
        fullUrl: 'Patient/${patient.id}',
        resource: patient,
      ));

      // Add related resources
      final encounters = HiveStore.getEncountersByPatient(patient.id);
      for (final encounter in encounters) {
        entries.add(BundleEntry(
          fullUrl: 'Encounter/${encounter.id}',
          resource: encounter,
        ));
      }

      final immunizations = HiveStore.getImmunizationsByPatient(patient.id);
      for (final immunization in immunizations) {
        entries.add(BundleEntry(
          fullUrl: 'Immunization/${immunization.id}',
          resource: immunization,
        ));
      }

      final reminders = HiveStore.getRemindersByPatient(patient.id);
      for (final reminder in reminders) {
        entries.add(BundleEntry(
          fullUrl: 'Reminder/${reminder.id}',
          resource: reminder,
        ));
      }
    }

    final updatedBundle = bundle.copyWith(
      total: entries.length,
      entry: entries,
    );

    return updatedBundle;
  }

  String exportBundleToJson(Bundle bundle) {
    return jsonEncode(bundle.toJson());
  }

  Map<String, dynamic> exportBundleToMap(Bundle bundle) {
    return bundle.toJson();
  }

  Future<String> exportPatientDataAsJson(String patientId, {
    String? purpose,
    ConsentStatus? consentStatus,
    String? exportedBy,
  }) async {
    final bundle = await createPatientBundle(
      patientId,
      purpose: purpose,
      consentStatus: consentStatus,
      exportedBy: exportedBy,
    );
    return exportBundleToJson(bundle);
  }

  Future<Map<String, dynamic>> exportPatientDataAsMap(String patientId, {
    String? purpose,
    ConsentStatus? consentStatus,
    String? exportedBy,
  }) async {
    final bundle = await createPatientBundle(
      patientId,
      purpose: purpose,
      consentStatus: consentStatus,
      exportedBy: exportedBy,
    );
    return exportBundleToMap(bundle);
  }

  // Validation methods
  bool validateBundle(Bundle bundle) {
    if (bundle.id.isEmpty) return false;
    if (bundle.type == null) return false;
    if (bundle.entry == null || bundle.entry!.isEmpty) return false;
    if (bundle.total != bundle.entry!.length) return false;

    // Validate each entry
    for (final entry in bundle.entry!) {
      if (entry.fullUrl == null || entry.fullUrl!.isEmpty) return false;
      if (entry.resource == null) return false;
    }

    return true;
  }

  List<String> validateBundleWithErrors(Bundle bundle) {
    final errors = <String>[];

    if (bundle.id.isEmpty) {
      errors.add('Bundle ID is required');
    }

    if (bundle.type == null) {
      errors.add('Bundle type is required');
    }

    if (bundle.entry == null || bundle.entry!.isEmpty) {
      errors.add('Bundle must contain at least one entry');
    }

    if (bundle.total != bundle.entry!.length) {
      errors.add('Bundle total count does not match entry count');
    }

    // Validate each entry
    for (int i = 0; i < (bundle.entry?.length ?? 0); i++) {
      final entry = bundle.entry![i];
      if (entry.fullUrl == null || entry.fullUrl!.isEmpty) {
        errors.add('Entry $i: fullUrl is required');
      }
      if (entry.resource == null) {
        errors.add('Entry $i: resource is required');
      }
    }

    return errors;
  }

  // ABDM compliance methods
  bool isABDMCompliant(Bundle bundle) {
    // Check for required ABDM fields and structure
    if (bundle.meta?.profile == null) return false;
    
    // Check if bundle contains required resources
    final hasPatient = bundle.entry?.any((entry) => 
        entry.fullUrl?.startsWith('Patient/') ?? false) ?? false;
    
    if (!hasPatient) return false;

    // Additional ABDM compliance checks can be added here
    return true;
  }

  Bundle addABDMCompliance(Bundle bundle) {
    // Add ABDM-specific metadata and extensions
    final abdmMeta = Meta(
      profile: ['https://abdm.gov.in/fhir/StructureDefinition/Bundle'],
      lastUpdated: DateTime.now(),
    );

    final abdmExtensions = [
      Extension(
        url: 'https://abdm.gov.in/fhir/StructureDefinition/abdm-bundle-purpose',
        value: bundle.purpose,
      ),
      Extension(
        url: 'https://abdm.gov.in/fhir/StructureDefinition/abdm-consent-status',
        value: bundle.consentStatus.name,
      ),
    ];

    return bundle.copyWith(
      meta: abdmMeta,
      extension: abdmExtensions,
    );
  }

  // Consent management
  Future<void> recordConsent(String patientId, String purpose, ConsentStatus status, String givenBy) async {
    final consent = ConsentRecord(
      id: _uuid.v4(),
      patientId: patientId,
      purpose: purpose,
      status: status,
      givenAt: status == ConsentStatus.given ? DateTime.now() : null,
      givenBy: status == ConsentStatus.given ? givenBy : null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await HiveStore.saveConsent(consent);
  }

  Future<bool> hasConsent(String patientId, String purpose) async {
    final consents = HiveStore.getConsentsByPatient(patientId);
    return consents.any((consent) => 
        consent.purpose == purpose && 
        consent.status == ConsentStatus.given &&
        (consent.expiresAt == null || consent.expiresAt!.isAfter(DateTime.now())));
  }

  Future<void> revokeConsent(String patientId, String purpose, String revokedBy) async {
    final consents = HiveStore.getConsentsByPatient(patientId);
    final activeConsent = consents.firstWhere(
      (consent) => consent.purpose == purpose && consent.status == ConsentStatus.given,
      orElse: () => ConsentRecord(id: '', patientId: '', purpose: '', status: ConsentStatus.notGiven, createdAt: DateTime.now(), updatedAt: DateTime.now()),
    );

    if (activeConsent.id.isNotEmpty) {
      final revokedConsent = activeConsent.copyWith(
        status: ConsentStatus.revoked,
        revokedAt: DateTime.now(),
        revokedBy: revokedBy,
        updatedAt: DateTime.now(),
      );

      await HiveStore.saveConsent(revokedConsent);
    }
  }
}
