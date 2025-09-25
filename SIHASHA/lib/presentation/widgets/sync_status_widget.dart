import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sync_provider.dart';
import '../../core/constants/app_colors.dart';

class SyncStatusWidget extends StatelessWidget {
  final bool showLastSync;
  final bool compact;

  const SyncStatusWidget({
    super.key,
    this.showLastSync = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<SyncProvider>(
      builder: (context, syncProvider, child) {
        if (compact) {
          return _buildCompactStatus(syncProvider);
        } else {
          return _buildFullStatus(syncProvider);
        }
      },
    );
  }

  Widget _buildCompactStatus(SyncProvider syncProvider) {
    Color statusColor;
    IconData statusIcon;
    
    if (syncProvider.isSyncing) {
      statusColor = Colors.orange;
      statusIcon = Icons.sync;
    } else if (syncProvider.isSynced) {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
    } else {
      statusColor = Colors.red;
      statusIcon = Icons.sync_problem;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (syncProvider.isSyncing)
          const SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          Icon(statusIcon, size: 12, color: statusColor),
        const SizedBox(width: 4),
        Text(
          syncProvider.syncStatus,
          style: TextStyle(
            fontSize: 10,
            color: statusColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildFullStatus(SyncProvider syncProvider) {
    Color statusColor;
    IconData statusIcon;
    
    if (syncProvider.isSyncing) {
      statusColor = Colors.orange;
      statusIcon = Icons.sync;
    } else if (syncProvider.isSynced) {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
    } else {
      statusColor = Colors.red;
      statusIcon = Icons.sync_problem;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (syncProvider.isSyncing)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(statusIcon, size: 16, color: statusColor),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                syncProvider.syncStatus,
                style: TextStyle(
                  fontSize: 12,
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (showLastSync && syncProvider.lastSyncTime != null)
                Text(
                  'Last sync: ${syncProvider.getLastSyncText()}',
                  style: TextStyle(
                    fontSize: 10,
                    color: statusColor.withOpacity(0.7),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SyncProvider>(
      builder: (context, syncProvider, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: syncProvider.isSynced ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            border: Border(
              top: BorderSide(
                color: syncProvider.isSynced ? Colors.green : Colors.red,
                width: 2,
              ),
            ),
          ),
          child: Row(
            children: [
              if (syncProvider.isSyncing)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  syncProvider.isSynced ? Icons.cloud_done : Icons.cloud_off,
                  color: syncProvider.isSynced ? Colors.green : Colors.red,
                  size: 20,
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      syncProvider.isSynced ? 'Data Synced' : 'Sync Required',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: syncProvider.isSynced ? Colors.green : Colors.red,
                      ),
                    ),
                    if (syncProvider.lastSyncTime != null)
                      Text(
                        'Last sync: ${syncProvider.getLastSyncText()}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ),
              if (!syncProvider.isSynced && !syncProvider.isSyncing)
                TextButton(
                  onPressed: () => syncProvider.startSync(),
                  child: const Text('Sync Now'),
                ),
            ],
          ),
        );
      },
    );
  }
}





