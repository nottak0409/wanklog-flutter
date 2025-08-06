import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/pet_provider.dart';
import '../providers/daily_record_provider.dart';
import '../models/daily_record.dart';
import '../components/daily_summary_card.dart';
import '../components/weekly_summary_card.dart';
import '../components/pet_profile_card.dart';
import '../components/notification_card.dart';
import '../components/banner_ad_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(petProvider.notifier).loadPets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentPet = ref.watch(currentPetProvider);
    final petState = ref.watch(petProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('わんこログ'),
        centerTitle: true,
      ),
      body: petState.when(
        data: (pets) {
          if (pets.isEmpty) {
            return const _EmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async {
              await ref.read(petProvider.notifier).loadPets();
              if (currentPet != null) {
                await ref.read(dailyRecordProvider.notifier).loadRecords();
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (currentPet != null) ...[
                    PetProfileCard(pet: currentPet),
                    const SizedBox(height: 16),
                    DailySummaryCard(petId: currentPet.id!),
                    const SizedBox(height: 16),
                    WeeklySummaryCard(petId: currentPet.id!),
                    const SizedBox(height: 16),
                    const NotificationCard(),
                    const SizedBox(height: 16),
                    const BannerAdWidget(),
                  ],
                ],
              ),
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              Text(
                'エラーが発生しました',
                style: Theme.of(context).textTheme.headlineSmall,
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
                  ref.read(petProvider.notifier).loadPets();
                },
                child: const Text('再試行'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: currentPet != null
          ? FloatingActionButton(
              onPressed: () => _showAddRecordDialog(context, currentPet.id!),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  void _showAddRecordDialog(BuildContext context, int petId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              '記録を追加',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            ...ActivityType.values.map((type) => _buildActivityTile(
                  context,
                  type,
                  petId,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityTile(BuildContext context, ActivityType type, int petId) {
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

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color),
      ),
      title: Text(type.displayName),
      onTap: () {
        Navigator.pop(context);
        _addQuickRecord(petId, type);
      },
    );
  }

  void _addQuickRecord(int petId, ActivityType type) async {
    final record = DailyRecord(
      petId: petId,
      recordDate: DateTime.now(),
      activityType: type,
    );

    try {
      await ref.read(dailyRecordProvider.notifier).addRecord(record);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${type.displayName}を記録しました'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('記録の保存に失敗しました: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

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
              size: 100,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              'ペットを追加しましょう',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              '最初のペットを追加して\nわんこログを始めましょう',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[500],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                // Navigate to add pet screen
                // This would be implemented with go_router
              },
              icon: const Icon(Icons.add),
              label: const Text('ペットを追加'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}