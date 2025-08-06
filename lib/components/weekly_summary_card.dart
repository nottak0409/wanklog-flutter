import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/daily_record_provider.dart';
import '../models/daily_record.dart';

class WeeklySummaryCard extends ConsumerWidget {
  final int petId;

  const WeeklySummaryCard({
    required this.petId,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeklySummary = ref.watch(weeklySummaryProvider(petId));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bar_chart,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  '今週の記録',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            weeklySummary.when(
              data: (summary) {
                if (summary.isEmpty || summary.values.every((v) => v == 0)) {
                  return const _EmptySummaryMessage();
                }

                final maxCount = summary.values.fold<int>(0, (a, b) => a > b ? a : b);
                
                return Column(
                  children: ActivityType.values.map((type) {
                    final count = summary[type.name] ?? 0;
                    return _buildProgressBar(context, type, count, maxCount);
                  }).toList(),
                );
              },
              loading: () => const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) => _buildErrorMessage(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar(
    BuildContext context,
    ActivityType type,
    int count,
    int maxCount,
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

    final progress = maxCount > 0 ? count / maxCount : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    type.displayName,
                    style: Theme.of(context).textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 30,
            child: Text(
              count.toString(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage(BuildContext context) {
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

class _EmptySummaryMessage extends StatelessWidget {
  const _EmptySummaryMessage();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Icon(
            Icons.show_chart,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 8),
          Text(
            'まだ今週の記録がありません',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 4),
          Text(
            '記録を追加すると週間サマリーが表示されます',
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