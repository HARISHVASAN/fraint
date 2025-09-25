// FHIR Core Models
export 'fhir_models.dart';

// Domain Models
export 'patient.dart';
export 'encounter.dart';
export 'immunization.dart';
export 'observation.dart';
export 'care_plan.dart';
export 'bundle.dart';

// User and Authentication
export 'user.dart';

// Reminders and Notifications
export 'reminder.dart';

// Offline Sync
export 'outbox.dart';

// Common Enums
enum SyncStatus {
  pending,
  syncing,
  synced,
  failed,
  conflict,
}

enum ConsentStatus {
  notGiven,
  given,
  revoked,
  expired,
}

enum UserRole {
  asha,
  phc,
  admin,
}

enum EncounterType {
  anc,
  childImmunization,
  generalCheckup,
  emergency,
  followUp,
}

enum ReminderType {
  immunization,
  ancVisit,
  postnatalVisit,
  followUp,
  pmsma,
  generalCheckup,
}

enum ReminderStatus {
  pending,
  completed,
  cancelled,
  rescheduled,
}

enum CarePlanType {
  anc,
  childImmunization,
  postnatalCare,
  familyPlanning,
  nutrition,
  generalHealth,
}

enum OutboxOperation {
  create,
  update,
  delete,
}

enum OutboxStatus {
  pending,
  syncing,
  synced,
  failed,
  conflict,
}

enum ConflictResolutionStrategy {
  useLocal,
  useRemote,
  merge,
  manual,
}
