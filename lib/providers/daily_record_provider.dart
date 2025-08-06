import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/daily_record.dart';
import '../database/database_helper.dart';

class DailyRecordNotifier extends StateNotifier<AsyncValue<List<DailyRecord>>> {
  DailyRecordNotifier() : super(const AsyncValue.loading());

  final _databaseHelper = DatabaseHelper.instance;

  Future<void> loadRecords({int? petId, DateTime? date}) async {
    try {
      state = const AsyncValue.loading();
      final records = await _databaseHelper.getDailyRecords(
        petId: petId,
        date: date,
      );
      state = AsyncValue.data(records);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addRecord(DailyRecord record) async {
    try {
      await _databaseHelper.insertDailyRecord(record);
      await loadRecords();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateRecord(DailyRecord record) async {
    try {
      await _databaseHelper.updateDailyRecord(record);
      await loadRecords();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteRecord(int recordId) async {
    try {
      await _databaseHelper.deleteDailyRecord(recordId);
      await loadRecords();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<List<DailyRecord>> getTodayRecords(int petId) async {
    try {
      final today = DateTime.now();
      return await _databaseHelper.getDailyRecords(
        petId: petId,
        date: today,
      );
    } catch (error) {
      return [];
    }
  }

  Future<Map<String, int>> getWeeklySummary(int petId) async {
    try {
      final now = DateTime.now();
      final weekStart = now.subtract(Duration(days: now.weekday - 1));
      final records = <DailyRecord>[];
      
      for (int i = 0; i < 7; i++) {
        final date = weekStart.add(Duration(days: i));
        final dayRecords = await _databaseHelper.getDailyRecords(
          petId: petId,
          date: date,
        );
        records.addAll(dayRecords);
      }

      final summary = <String, int>{};
      for (final type in ActivityType.values) {
        summary[type.name] = records
            .where((record) => record.activityType == type)
            .length;
      }

      return summary;
    } catch (error) {
      return {};
    }
  }
}

final dailyRecordProvider = StateNotifierProvider<DailyRecordNotifier, AsyncValue<List<DailyRecord>>>(
  (ref) => DailyRecordNotifier(),
);

final todayRecordsProvider = FutureProvider.family<List<DailyRecord>, int?>((ref, petId) async {
  if (petId == null) return [];
  
  final notifier = ref.read(dailyRecordProvider.notifier);
  return await notifier.getTodayRecords(petId);
});

final weeklySummaryProvider = FutureProvider.family<Map<String, int>, int?>((ref, petId) async {
  if (petId == null) return {};
  
  final notifier = ref.read(dailyRecordProvider.notifier);
  return await notifier.getWeeklySummary(petId);
});