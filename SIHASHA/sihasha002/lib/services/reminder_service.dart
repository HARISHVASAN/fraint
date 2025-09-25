import 'package:uuid/uuid.dart';
import '../models/models.dart';
import 'hive_store.dart';
import 'notification_service.dart';

class ReminderService {
  static final ReminderService _instance = ReminderService._internal();
  factory ReminderService() => _instance;
  ReminderService._internal();

  static final Uuid _uuid = const Uuid();

  // National Immunization Schedule (NIS) - India
  static const Map<String, List<ImmunizationSchedule>> _nisSchedule = {
    'BCG': [
      ImmunizationSchedule(ageInDays: 0, doseNumber: 1, totalDoses: 1),
    ],
    'OPV': [
      ImmunizationSchedule(ageInDays: 0, doseNumber: 1, totalDoses: 4),
      ImmunizationSchedule(ageInDays: 42, doseNumber: 2, totalDoses: 4),
      ImmunizationSchedule(ageInDays: 70, doseNumber: 3, totalDoses: 4),
      ImmunizationSchedule(ageInDays: 270, doseNumber: 4, totalDoses: 4),
    ],
    'DPT': [
      ImmunizationSchedule(ageInDays: 42, doseNumber: 1, totalDoses: 3),
      ImmunizationSchedule(ageInDays: 70, doseNumber: 2, totalDoses: 3),
      ImmunizationSchedule(ageInDays: 98, doseNumber: 3, totalDoses: 3),
    ],
    'Hepatitis B': [
      ImmunizationSchedule(ageInDays: 0, doseNumber: 1, totalDoses: 3),
      ImmunizationSchedule(ageInDays: 42, doseNumber: 2, totalDoses: 3),
      ImmunizationSchedule(ageInDays: 98, doseNumber: 3, totalDoses: 3),
    ],
    'Measles': [
      ImmunizationSchedule(ageInDays: 270, doseNumber: 1, totalDoses: 2),
      ImmunizationSchedule(ageInDays: 450, doseNumber: 2, totalDoses: 2),
    ],
    'Vitamin A': [
      ImmunizationSchedule(ageInDays: 270, doseNumber: 1, totalDoses: 9),
      ImmunizationSchedule(ageInDays: 300, doseNumber: 2, totalDoses: 9),
      ImmunizationSchedule(ageInDays: 330, doseNumber: 3, totalDoses: 9),
      ImmunizationSchedule(ageInDays: 360, doseNumber: 4, totalDoses: 9),
      ImmunizationSchedule(ageInDays: 390, doseNumber: 5, totalDoses: 9),
      ImmunizationSchedule(ageInDays: 420, doseNumber: 6, totalDoses: 9),
      ImmunizationSchedule(ageInDays: 450, doseNumber: 7, totalDoses: 9),
      ImmunizationSchedule(ageInDays: 480, doseNumber: 8, totalDoses: 9),
      ImmunizationSchedule(ageInDays: 510, doseNumber: 9, totalDoses: 9),
    ],
  };

  // ANC Schedule - 4 visits as per guidelines
  static const List<ANCSchedule> _ancSchedule = [
    ANCSchedule(visitNumber: 1, gestationalWeeks: 12, description: 'First ANC visit'),
    ANCSchedule(visitNumber: 2, gestationalWeeks: 20, description: 'Second ANC visit'),
    ANCSchedule(visitNumber: 3, gestationalWeeks: 28, description: 'Third ANC visit'),
    ANCSchedule(visitNumber: 4, gestationalWeeks: 36, description: 'Fourth ANC visit'),
  ];

  Future<void> createImmunizationReminders(String patientId, DateTime birthDate) async {
    final patient = HiveStore.getPatient(patientId);
    if (patient == null) return;

    for (final entry in _nisSchedule.entries) {
      final vaccineName = entry.key;
      final schedules = entry.value;

      for (final schedule in schedules) {
        final dueDate = birthDate.add(Duration(days: schedule.ageInDays));
        
        // Check if immunization already exists
        final existingImmunizations = HiveStore.getImmunizationsByPatient(patientId);
        final existingImmunization = existingImmunizations.firstWhere(
          (imm) => imm.vaccineName == vaccineName && imm.doseNumber == schedule.doseNumber,
          orElse: () => Immunization(id: ''),
        );

        if (existingImmunization.id.isEmpty) {
          final reminder = Reminder(
            id: _uuid.v4(),
            patientId: patientId,
            type: ReminderType.immunization,
            title: '$vaccineName Dose ${schedule.doseNumber}',
            description: 'Due for $vaccineName vaccination (Dose ${schedule.doseNumber}/${schedule.totalDoses})',
            dueDate: dueDate,
            priority: _getImmunizationPriority(vaccineName, schedule.doseNumber),
            vaccineName: vaccineName,
            doseNumber: schedule.doseNumber,
            totalDoses: schedule.totalDoses,
            ashaWorkerId: patient.ashaWorkerId,
            phcId: patient.phcId,
            village: patient.village,
            ward: patient.ward,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          await HiveStore.saveReminder(reminder);
          await NotificationService().scheduleReminder(reminder);
        }
      }
    }
  }

  Future<void> createANCReminders(String patientId, DateTime lastMenstrualPeriod) async {
    final patient = HiveStore.getPatient(patientId);
    if (patient == null) return;

    for (final schedule in _ancSchedule) {
      final dueDate = lastMenstrualPeriod.add(Duration(days: schedule.gestationalWeeks * 7));
      
      // Check if ANC visit already exists
      final existingEncounters = HiveStore.getEncountersByPatient(patientId);
      final existingEncounter = existingEncounters.firstWhere(
        (enc) => enc.encounterType == EncounterType.anc && 
                 enc.ancVisitNumber == schedule.visitNumber.toString(),
        orElse: () => Encounter(id: '', encounterType: EncounterType.anc),
      );

      if (existingEncounter.id.isEmpty) {
        final reminder = Reminder(
          id: _uuid.v4(),
          patientId: patientId,
          type: ReminderType.ancVisit,
          title: 'ANC Visit ${schedule.visitNumber}',
          description: '${schedule.description} - ${schedule.gestationalWeeks} weeks',
          dueDate: dueDate,
          priority: _getANCPriority(schedule.visitNumber),
          ancVisitNumber: schedule.visitNumber.toString(),
          ashaWorkerId: patient.ashaWorkerId,
          phcId: patient.phcId,
          village: patient.village,
          ward: patient.ward,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await HiveStore.saveReminder(reminder);
        await NotificationService().scheduleReminder(reminder);
      }
    }
  }

  Future<void> createPMSMAReminders(String patientId, DateTime lastMenstrualPeriod) async {
    final patient = HiveStore.getPatient(patientId);
    if (patient == null) return;

    // PMSMA is on 9th of every month
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month, 9);
    
    if (currentMonth.isAfter(now)) {
      final reminder = Reminder(
        id: _uuid.v4(),
        patientId: patientId,
        type: ReminderType.pmsma,
        title: 'PMSMA Day',
        description: 'Monthly PMSMA checkup day',
        dueDate: currentMonth,
        priority: 5, // Highest priority
        ashaWorkerId: patient.ashaWorkerId,
        phcId: patient.phcId,
        village: patient.village,
        ward: patient.ward,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await HiveStore.saveReminder(reminder);
      await NotificationService().scheduleReminder(reminder);
    }
  }

  Future<void> createFollowUpReminder(String patientId, String description, DateTime dueDate) async {
    final patient = HiveStore.getPatient(patientId);
    if (patient == null) return;

    final reminder = Reminder(
      id: _uuid.v4(),
      patientId: patientId,
      type: ReminderType.followUp,
      title: 'Follow-up Visit',
      description: description,
      dueDate: dueDate,
      priority: 3,
      ashaWorkerId: patient.ashaWorkerId,
      phcId: patient.phcId,
      village: patient.village,
      ward: patient.ward,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await HiveStore.saveReminder(reminder);
    await NotificationService().scheduleReminder(reminder);
  }

  Future<void> markReminderCompleted(String reminderId, String completedBy) async {
    final reminder = HiveStore.getReminder(reminderId);
    if (reminder == null) return;

    final completedReminder = reminder.copyWith(
      status: ReminderStatus.completed,
      completedAt: DateTime.now(),
      completedBy: completedBy,
      updatedAt: DateTime.now(),
    );

    await HiveStore.saveReminder(completedReminder);
    await NotificationService().cancelReminder(reminderId);
  }

  Future<void> rescheduleReminder(String reminderId, DateTime newDueDate, String reason) async {
    final reminder = HiveStore.getReminder(reminderId);
    if (reminder == null) return;

    // Cancel existing notification
    await NotificationService().cancelReminder(reminderId);

    final rescheduledReminder = reminder.copyWith(
      dueDate: newDueDate,
      status: ReminderStatus.rescheduled,
      notes: '${reminder.notes ?? ''}\nRescheduled: $reason'.trim(),
      updatedAt: DateTime.now(),
    );

    await HiveStore.saveReminder(rescheduledReminder);
    await NotificationService().scheduleReminder(rescheduledReminder);
  }

  Future<void> cancelReminder(String reminderId, String reason) async {
    final reminder = HiveStore.getReminder(reminderId);
    if (reminder == null) return;

    await NotificationService().cancelReminder(reminderId);

    final cancelledReminder = reminder.copyWith(
      status: ReminderStatus.cancelled,
      notes: '${reminder.notes ?? ''}\nCancelled: $reason'.trim(),
      updatedAt: DateTime.now(),
    );

    await HiveStore.saveReminder(cancelledReminder);
  }

  List<Reminder> getDueReminders() {
    return HiveStore.getDueReminders();
  }

  List<Reminder> getTodayReminders() {
    return HiveStore.getTodayReminders();
  }

  List<Reminder> getOverdueReminders() {
    final now = DateTime.now();
    return HiveStore.getAllReminders()
        .where((reminder) => reminder.isOverdue)
        .toList();
  }

  List<Reminder> getRemindersByPatient(String patientId) {
    return HiveStore.getRemindersByPatient(patientId);
  }

  List<Reminder> getRemindersByAshaWorker(String ashaWorkerId) {
    return HiveStore.getAllReminders()
        .where((reminder) => reminder.ashaWorkerId == ashaWorkerId)
        .toList();
  }

  List<Reminder> getRemindersByType(ReminderType type) {
    return HiveStore.getAllReminders()
        .where((reminder) => reminder.type == type)
        .toList();
  }

  // Analytics methods
  Map<String, int> getReminderStatistics() {
    final reminders = HiveStore.getAllReminders();
    
    return {
      'total': reminders.length,
      'pending': reminders.where((r) => r.status == ReminderStatus.pending).length,
      'completed': reminders.where((r) => r.status == ReminderStatus.completed).length,
      'overdue': reminders.where((r) => r.isOverdue).length,
      'today': reminders.where((r) => r.isDueToday).length,
    };
  }

  Map<String, int> getImmunizationCoverage() {
    final reminders = HiveStore.getAllReminders()
        .where((r) => r.type == ReminderType.immunization)
        .toList();

    final coverage = <String, int>{};
    
    for (final reminder in reminders) {
      final vaccine = reminder.vaccineName ?? 'Unknown';
      coverage[vaccine] = (coverage[vaccine] ?? 0) + 1;
    }

    return coverage;
  }

  Map<String, int> getANCCoverage() {
    final reminders = HiveStore.getAllReminders()
        .where((r) => r.type == ReminderType.ancVisit)
        .toList();

    final coverage = <String, int>{};
    
    for (final reminder in reminders) {
      final visit = reminder.ancVisitNumber ?? 'Unknown';
      coverage['ANC Visit $visit'] = (coverage['ANC Visit $visit'] ?? 0) + 1;
    }

    return coverage;
  }

  int _getImmunizationPriority(String vaccineName, int doseNumber) {
    // Higher priority for critical vaccines and first doses
    if (vaccineName == 'BCG' || vaccineName == 'OPV') return 5;
    if (doseNumber == 1) return 4;
    return 3;
  }

  int _getANCPriority(int visitNumber) {
    // Higher priority for first ANC visit
    if (visitNumber == 1) return 5;
    return 4;
  }
}

class ImmunizationSchedule {
  final int ageInDays;
  final int doseNumber;
  final int totalDoses;

  const ImmunizationSchedule({
    required this.ageInDays,
    required this.doseNumber,
    required this.totalDoses,
  });
}

class ANCSchedule {
  final int visitNumber;
  final int gestationalWeeks;
  final String description;

  const ANCSchedule({
    required this.visitNumber,
    required this.gestationalWeeks,
    required this.description,
  });
}
