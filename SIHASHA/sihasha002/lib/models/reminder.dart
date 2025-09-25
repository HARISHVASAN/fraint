import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'patient.dart';

part 'reminder.g.dart';

@HiveType(typeId: 90)
@JsonSerializable()
class Reminder extends Equatable {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String patientId;
  
  @HiveField(2)
  final ReminderType type;
  
  @HiveField(3)
  final String title;
  
  @HiveField(4)
  final String description;
  
  @HiveField(5)
  final DateTime dueDate;
  
  @HiveField(6)
  final DateTime? completedAt;
  
  @HiveField(7)
  final String? completedBy;
  
  @HiveField(8)
  final ReminderStatus status;
  
  @HiveField(9)
  final int priority;
  
  @HiveField(10)
  final String? vaccineName;
  
  @HiveField(11)
  final int? doseNumber;
  
  @HiveField(12)
  final int? totalDoses;
  
  @HiveField(13)
  final String? ancVisitNumber;
  
  @HiveField(14)
  final String? notes;
  
  @HiveField(15)
  final String? ashaWorkerId;
  
  @HiveField(16)
  final String? phcId;
  
  @HiveField(17)
  final String? village;
  
  @HiveField(18)
  final String? ward;
  
  @HiveField(19)
  final DateTime createdAt;
  
  @HiveField(20)
  final DateTime updatedAt;
  
  @HiveField(21)
  final String? createdBy;
  
  @HiveField(22)
  final String? updatedBy;
  
  @HiveField(23)
  final SyncStatus syncStatus;

  const Reminder({
    required this.id,
    required this.patientId,
    required this.type,
    required this.title,
    required this.description,
    required this.dueDate,
    this.completedAt,
    this.completedBy,
    this.status = ReminderStatus.pending,
    this.priority = 1,
    this.vaccineName,
    this.doseNumber,
    this.totalDoses,
    this.ancVisitNumber,
    this.notes,
    this.ashaWorkerId,
    this.phcId,
    this.village,
    this.ward,
    required this.createdAt,
    required this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.syncStatus = SyncStatus.pending,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) => _$ReminderFromJson(json);
  Map<String, dynamic> toJson() => _$ReminderToJson(this);

  Reminder copyWith({
    String? id,
    String? patientId,
    ReminderType? type,
    String? title,
    String? description,
    DateTime? dueDate,
    DateTime? completedAt,
    String? completedBy,
    ReminderStatus? status,
    int? priority,
    String? vaccineName,
    int? doseNumber,
    int? totalDoses,
    String? ancVisitNumber,
    String? notes,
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
    return Reminder(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
      completedBy: completedBy ?? this.completedBy,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      vaccineName: vaccineName ?? this.vaccineName,
      doseNumber: doseNumber ?? this.doseNumber,
      totalDoses: totalDoses ?? this.totalDoses,
      ancVisitNumber: ancVisitNumber ?? this.ancVisitNumber,
      notes: notes ?? this.notes,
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

  bool get isOverdue {
    return status == ReminderStatus.pending && dueDate.isBefore(DateTime.now());
  }

  bool get isDueToday {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return dueDay.isAtSameMomentAs(today);
  }

  bool get isDueThisWeek {
    final now = DateTime.now();
    final weekFromNow = now.add(const Duration(days: 7));
    return dueDate.isAfter(now) && dueDate.isBefore(weekFromNow);
  }

  @override
  List<Object?> get props => [
    id,
    patientId,
    type,
    title,
    description,
    dueDate,
    completedAt,
    completedBy,
    status,
    priority,
    vaccineName,
    doseNumber,
    totalDoses,
    ancVisitNumber,
    notes,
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

enum ReminderType {
  @HiveField(0)
  immunization,
  @HiveField(1)
  ancVisit,
  @HiveField(2)
  postnatalVisit,
  @HiveField(3)
  followUp,
  @HiveField(4)
  pmsma,
  @HiveField(5)
  generalCheckup,
}

enum ReminderStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  completed,
  @HiveField(2)
  cancelled,
  @HiveField(3)
  rescheduled,
}

@HiveType(typeId: 91)
@JsonSerializable()
class NotificationSettings extends Equatable {
  @HiveField(0)
  final String userId;
  
  @HiveField(1)
  final bool immunizationReminders;
  
  @HiveField(2)
  final bool ancReminders;
  
  @HiveField(3)
  final bool pmsmaReminders;
  
  @HiveField(4)
  final bool followUpReminders;
  
  @HiveField(5)
  final bool syncNotifications;
  
  @HiveField(6)
  final bool emergencyAlerts;
  
  @HiveField(7)
  final int reminderAdvanceDays;
  
  @HiveField(8)
  final List<int> reminderHours; // Hours of day to send reminders
  
  @HiveField(9)
  final bool enableSound;
  
  @HiveField(10)
  final bool enableVibration;
  
  @HiveField(11)
  final DateTime createdAt;
  
  @HiveField(12)
  final DateTime updatedAt;

  const NotificationSettings({
    required this.userId,
    this.immunizationReminders = true,
    this.ancReminders = true,
    this.pmsmaReminders = true,
    this.followUpReminders = true,
    this.syncNotifications = true,
    this.emergencyAlerts = true,
    this.reminderAdvanceDays = 1,
    this.reminderHours = const [9, 15, 18],
    this.enableSound = true,
    this.enableVibration = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) => _$NotificationSettingsFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationSettingsToJson(this);

  NotificationSettings copyWith({
    String? userId,
    bool? immunizationReminders,
    bool? ancReminders,
    bool? pmsmaReminders,
    bool? followUpReminders,
    bool? syncNotifications,
    bool? emergencyAlerts,
    int? reminderAdvanceDays,
    List<int>? reminderHours,
    bool? enableSound,
    bool? enableVibration,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NotificationSettings(
      userId: userId ?? this.userId,
      immunizationReminders: immunizationReminders ?? this.immunizationReminders,
      ancReminders: ancReminders ?? this.ancReminders,
      pmsmaReminders: pmsmaReminders ?? this.pmsmaReminders,
      followUpReminders: followUpReminders ?? this.followUpReminders,
      syncNotifications: syncNotifications ?? this.syncNotifications,
      emergencyAlerts: emergencyAlerts ?? this.emergencyAlerts,
      reminderAdvanceDays: reminderAdvanceDays ?? this.reminderAdvanceDays,
      reminderHours: reminderHours ?? this.reminderHours,
      enableSound: enableSound ?? this.enableSound,
      enableVibration: enableVibration ?? this.enableVibration,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    userId,
    immunizationReminders,
    ancReminders,
    pmsmaReminders,
    followUpReminders,
    syncNotifications,
    emergencyAlerts,
    reminderAdvanceDays,
    reminderHours,
    enableSound,
    enableVibration,
    createdAt,
    updatedAt,
  ];
}
