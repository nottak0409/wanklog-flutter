import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/daily_record_provider.dart';
import '../models/daily_record.dart';

class DailySummaryCard extends ConsumerWidget {
  final int petId;

  const DailySummaryCard({
    required this.petId,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayRecords = ref.watch(todayRecordsProvider(petId));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.today,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  '今日の記録',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                Text(
                  DateFormat('M月d日(E)', 'ja').format(DateTime.now()),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            todayRecords.when(
              data: (records) {
                if (records.isEmpty) {
                  return const _EmptyRecordsMessage();
                }

                final summary = _buildSummary(records);
                return Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: ActivityType.values.map((type) {
                        final count = summary[type] ?? 0;
                        return _buildActivityCounter(
                          context,
                          type,
                          count,
                        );
                      }).toList(),
                    ),
                    if (records.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),
                      _buildRecentActivity(context, records.first),
                    ],
                  ],
                );
              },
              loading: () => const SizedBox(
                height: 60,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) => _buildErrorMessage(context, error),
            ),
          ],
        ),
      ),
    );
  }

  Map<ActivityType, int> _buildSummary(List<DailyRecord> records) {
    final summary = <ActivityType, int>{};
    for (final type in ActivityType.values) {
      summary[type] = records.where((r) => r.activityType == type).length;
    }
    return summary;
  }

  Widget _buildActivityCounter(
    BuildContext context,
    ActivityType type,
    int count,
  ) {
    IconData icon;
    Color color;

    switch (type) {
      case ActivityType.meal:
        icon = Icons.restaurant;
        color = Colors.orange;
        break;
      case ActivityType.bathroom:
        icon = Icons.wc;
        color = Colors.blue;
        break;
      case ActivityType.exercise:
        icon = Icons.directions_run;
        color = Colors.green;
        break;
      case ActivityType.medicine:
        icon = Icons.medical_services;
        color = Colors.red;
        break;
      case ActivityType.other:
        icon = Icons.more_horiz;
        color = Colors.grey;
        break;
    }

    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            children: [
              Center(
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              if (count > 0)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    child: Text(
                      count.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          type.displayName,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildRecentActivity(BuildContext context, DailyRecord record) {
    return Row(
      children: [
        Text(
          '最新の記録:',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
        ),
        const SizedBox(width: 8),
        Text(
          record.activityType.displayName,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const Spacer(),
        Text(
          DateFormat('HH:mm').format(record.recordDate),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[500],
              ),
        ),
      ],
    );
  }

  Widget _buildErrorMessage(BuildContext context, dynamic error) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red[400],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'データの読み込みに失敗しました',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.red[400],
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRecordsMessage extends StatelessWidget {
  const _EmptyRecordsMessage();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Icon(
            Icons.event_note,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 8),
          Text(
            'まだ記録がありません',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 4),
          Text(
            '右下の + ボタンから記録を追加しましょう',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}