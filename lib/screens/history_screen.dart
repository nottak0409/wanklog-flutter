import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/daily_record_provider.dart';
import '../providers/pet_provider.dart';
import '../models/daily_record.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentPet = ref.read(currentPetProvider);
      if (currentPet != null) {
        ref.read(dailyRecordProvider.notifier).loadRecords(petId: currentPet.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentPet = ref.watch(currentPetProvider);
    final recordState = ref.watch(dailyRecordProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('記録履歴'),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              // Handle filter selection
              _onFilterSelected(value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('すべて'),
              ),
              const PopupMenuItem(
                value: 'meal',
                child: Text('食事のみ'),
              ),
              const PopupMenuItem(
                value: 'bathroom',
                child: Text('トイレのみ'),
              ),
              const PopupMenuItem(
                value: 'exercise',
                child: Text('運動のみ'),
              ),
            ],
          ),
        ],
      ),
      body: currentPet == null
          ? const _NoPetSelectedMessage()
          : RefreshIndicator(
              onRefresh: () async {
                await ref
                    .read(dailyRecordProvider.notifier)
                    .loadRecords(petId: currentPet.id);
              },
              child: recordState.when(
                data: (records) {
                  if (records.isEmpty) {
                    return const _EmptyHistoryMessage();
                  }

                  final groupedRecords = _groupRecordsByDate(records);
                  
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: groupedRecords.length,
                    itemBuilder: (context, index) {
                      final entry = groupedRecords.entries.elementAt(index);
                      final date = entry.key;
                      final dayRecords = entry.value;

                      return _buildDateGroup(context, date, dayRecords);
                    },
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (error, stackTrace) => _buildErrorMessage(context, error),
              ),
            ),
    );
  }

  Map<DateTime, List<DailyRecord>> _groupRecordsByDate(List<DailyRecord> records) {
    final grouped = <DateTime, List<DailyRecord>>{};
    
    for (final record in records) {
      final date = DateTime(
        record.recordDate.year,
        record.recordDate.month,
        record.recordDate.day,
      );
      
      if (!grouped.containsKey(date)) {
        grouped[date] = [];
      }
      grouped[date]!.add(record);
    }

    // Sort by date descending
    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    
    return Map.fromEntries(sortedEntries);
  }

  Widget _buildDateGroup(
    BuildContext context,
    DateTime date,
    List<DailyRecord> records,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Text(
                DateFormat('M月d日(E)', 'ja').format(date),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${records.length}件',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
        ),
        ...records.map((record) => _buildRecordTile(context, record)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildRecordTile(BuildContext context, DailyRecord record) {
    IconData icon;
    Color color;

    switch (record.activityType) {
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

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(record.activityType.displayName),
        subtitle: record.notes != null ? Text(record.notes!) : null,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              DateFormat('HH:mm').format(record.recordDate),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (record.photoPath != null)
              Icon(
                Icons.photo,
                size: 16,
                color: Colors.grey[600],
              ),
          ],
        ),
        onTap: () => _showRecordDetails(context, record),
      ),
    );
  }

  Widget _buildErrorMessage(BuildContext context, dynamic error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[400],
            ),
            const SizedBox(height: 16),
            Text(
              'データの読み込みに失敗しました',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.red[400],
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final currentPet = ref.read(currentPetProvider);
                if (currentPet != null) {
                  ref.read(dailyRecordProvider.notifier).loadRecords(
                        petId: currentPet.id,
                      );
                }
              },
              child: const Text('再試行'),
            ),
          ],
        ),
      ),
    );
  }

  void _onFilterSelected(String filter) {
    // Implement filtering logic
    final currentPet = ref.read(currentPetProvider);
    if (currentPet != null) {
      ref.read(dailyRecordProvider.notifier).loadRecords(petId: currentPet.id);
    }
  }

  void _showRecordDetails(BuildContext context, DailyRecord record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  record.activityType.displayName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '記録時刻: ${DateFormat('y年M月d日 HH:mm').format(record.recordDate)}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (record.notes != null) ...[
              const SizedBox(height: 12),
              Text(
                'メモ: ${record.notes}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    // Navigate to edit record
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('編集'),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _deleteRecord(record);
                  },
                  icon: const Icon(Icons.delete),
                  label: const Text('削除'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _deleteRecord(DailyRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('記録を削除'),
        content: const Text('この記録を削除してもよろしいですか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('削除'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );

    if (confirmed == true && record.id != null) {
      try {
        await ref.read(dailyRecordProvider.notifier).deleteRecord(record.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('記録を削除しました'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('削除に失敗しました: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}

class _NoPetSelectedMessage extends StatelessWidget {
  const _NoPetSelectedMessage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pets,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'ペットを選択してください',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistoryMessage extends StatelessWidget {
  const _EmptyHistoryMessage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '記録がありません',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'ホーム画面から記録を追加しましょう',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[500],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}