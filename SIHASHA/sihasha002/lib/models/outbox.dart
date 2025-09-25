import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'patient.dart';

part 'outbox.g.dart';

@HiveType(typeId: 100)
@JsonSerializable()
class OutboxItem extends Equatable {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String resourceType;
  
  @HiveField(2)
  final String resourceId;
  
  @HiveField(3)
  final OutboxOperation operation;
  
  @HiveField(4)
  final Map<String, dynamic> data;
  
  @HiveField(5)
  final OutboxStatus status;
  
  @HiveField(6)
  final int retryCount;
  
  @HiveField(7)
  final DateTime createdAt;
  
  @HiveField(8)
  final DateTime? lastAttemptAt;
  
  @HiveField(9)
  final DateTime? syncedAt;
  
  @HiveField(10)
  final String? errorMessage;
  
  @HiveField(11)
  final String? userId;
  
  @HiveField(12)
  final String? deviceId;
  
  @HiveField(13)
  final int priority;

  const OutboxItem({
    required this.id,
    required this.resourceType,
    required this.resourceId,
    required this.operation,
    required this.data,
    this.status = OutboxStatus.pending,
    this.retryCount = 0,
    required this.createdAt,
    this.lastAttemptAt,
    this.syncedAt,
    this.errorMessage,
    this.userId,
    this.deviceId,
    this.priority = 1,
  });

  factory OutboxItem.fromJson(Map<String, dynamic> json) => _$OutboxItemFromJson(json);
  Map<String, dynamic> toJson() => _$OutboxItemToJson(this);

  OutboxItem copyWith({
    String? id,
    String? resourceType,
    String? resourceId,
    OutboxOperation? operation,
    Map<String, dynamic>? data,
    OutboxStatus? status,
    int? retryCount,
    DateTime? createdAt,
    DateTime? lastAttemptAt,
    DateTime? syncedAt,
    String? errorMessage,
    String? userId,
    String? deviceId,
    int? priority,
  }) {
    return OutboxItem(
      id: id ?? this.id,
      resourceType: resourceType ?? this.resourceType,
      resourceId: resourceId ?? this.resourceId,
      operation: operation ?? this.operation,
      data: data ?? this.data,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      syncedAt: syncedAt ?? this.syncedAt,
      errorMessage: errorMessage ?? this.errorMessage,
      userId: userId ?? this.userId,
      deviceId: deviceId ?? this.deviceId,
      priority: priority ?? this.priority,
    );
  }

  bool get canRetry {
    return status == OutboxStatus.failed && retryCount < 3;
  }

  bool get isStale {
    final now = DateTime.now();
    final hoursSinceCreated = now.difference(createdAt).inHours;
    return hoursSinceCreated > 24;
  }

  @override
  List<Object?> get props => [
    id,
    resourceType,
    resourceId,
    operation,
    data,
    status,
    retryCount,
    createdAt,
    lastAttemptAt,
    syncedAt,
    errorMessage,
    userId,
    deviceId,
    priority,
  ];
}

enum OutboxOperation {
  @HiveField(0)
  create,
  @HiveField(1)
  update,
  @HiveField(2)
  delete,
}

enum OutboxStatus {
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

@HiveType(typeId: 101)
@JsonSerializable()
class SyncStatus extends Equatable {
  @HiveField(0)
  final String userId;
  
  @HiveField(1)
  final DateTime lastSyncAt;
  
  @HiveField(2)
  final int pendingCount;
  
  @HiveField(3)
  final int syncedCount;
  
  @HiveField(4)
  final int failedCount;
  
  @HiveField(5)
  final bool isOnline;
  
  @HiveField(6)
  final DateTime? lastOnlineAt;
  
  @HiveField(7)
  final DateTime? lastOfflineAt;
  
  @HiveField(8)
  final String? lastError;

  const SyncStatus({
    required this.userId,
    required this.lastSyncAt,
    this.pendingCount = 0,
    this.syncedCount = 0,
    this.failedCount = 0,
    this.isOnline = false,
    this.lastOnlineAt,
    this.lastOfflineAt,
    this.lastError,
  });

  factory SyncStatus.fromJson(Map<String, dynamic> json) => _$SyncStatusFromJson(json);
  Map<String, dynamic> toJson() => _$SyncStatusToJson(this);

  SyncStatus copyWith({
    String? userId,
    DateTime? lastSyncAt,
    int? pendingCount,
    int? syncedCount,
    int? failedCount,
    bool? isOnline,
    DateTime? lastOnlineAt,
    DateTime? lastOfflineAt,
    String? lastError,
  }) {
    return SyncStatus(
      userId: userId ?? this.userId,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      pendingCount: pendingCount ?? this.pendingCount,
      syncedCount: syncedCount ?? this.syncedCount,
      failedCount: failedCount ?? this.failedCount,
      isOnline: isOnline ?? this.isOnline,
      lastOnlineAt: lastOnlineAt ?? this.lastOnlineAt,
      lastOfflineAt: lastOfflineAt ?? this.lastOfflineAt,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  List<Object?> get props => [
    userId,
    lastSyncAt,
    pendingCount,
    syncedCount,
    failedCount,
    isOnline,
    lastOnlineAt,
    lastOfflineAt,
    lastError,
  ];
}

@HiveType(typeId: 102)
@JsonSerializable()
class ConflictResolution extends Equatable {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String resourceType;
  
  @HiveField(2)
  final String resourceId;
  
  @HiveField(3)
  final Map<String, dynamic> localData;
  
  @HiveField(4)
  final Map<String, dynamic> remoteData;
  
  @HiveField(5)
  final ConflictResolutionStrategy strategy;
  
  @HiveField(6)
  final Map<String, dynamic>? resolvedData;
  
  @HiveField(7)
  final DateTime createdAt;
  
  @HiveField(8)
  final DateTime? resolvedAt;
  
  @HiveField(9)
  final String? resolvedBy;
  
  @HiveField(10)
  final String? notes;

  const ConflictResolution({
    required this.id,
    required this.resourceType,
    required this.resourceId,
    required this.localData,
    required this.remoteData,
    required this.strategy,
    this.resolvedData,
    required this.createdAt,
    this.resolvedAt,
    this.resolvedBy,
    this.notes,
  });

  factory ConflictResolution.fromJson(Map<String, dynamic> json) => _$ConflictResolutionFromJson(json);
  Map<String, dynamic> toJson() => _$ConflictResolutionToJson(this);

  ConflictResolution copyWith({
    String? id,
    String? resourceType,
    String? resourceId,
    Map<String, dynamic>? localData,
    Map<String, dynamic>? remoteData,
    ConflictResolutionStrategy? strategy,
    Map<String, dynamic>? resolvedData,
    DateTime? createdAt,
    DateTime? resolvedAt,
    String? resolvedBy,
    String? notes,
  }) {
    return ConflictResolution(
      id: id ?? this.id,
      resourceType: resourceType ?? this.resourceType,
      resourceId: resourceId ?? this.resourceId,
      localData: localData ?? this.localData,
      remoteData: remoteData ?? this.remoteData,
      strategy: strategy ?? this.strategy,
      resolvedData: resolvedData ?? this.resolvedData,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      resolvedBy: resolvedBy ?? this.resolvedBy,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
    id,
    resourceType,
    resourceId,
    localData,
    remoteData,
    strategy,
    resolvedData,
    createdAt,
    resolvedAt,
    resolvedBy,
    notes,
  ];
}

enum ConflictResolutionStrategy {
  @HiveField(0)
  useLocal,
  @HiveField(1)
  useRemote,
  @HiveField(2)
  merge,
  @HiveField(3)
  manual,
}
