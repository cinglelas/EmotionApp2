import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/daily_record.dart';

/// Handles local persistence of daily records.
class StorageService extends GetxService {
  static const String _boxName = 'daily_records';

  late final Box<DailyRecord> _box;
  bool _initialized = false;

  /// Call during app startup to prepare Hive for use.
  Future<StorageService> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(dailyRecordTypeId)) {
      Hive.registerAdapter(DailyRecordAdapter());
    }

    _box = await Hive.openBox<DailyRecord>(_boxName);
    _initialized = true;
    return this;
  }

  Future<void> saveRecord(DailyRecord record) async {
    final box = _ensureBoxReady();
    await box.put(record.id, record);
  }

  List<DailyRecord> getLast30DaysRecords() {
    final box = _ensureBoxReady();
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    final floorCutoff = DateTime(cutoff.year, cutoff.month, cutoff.day);

    final records = box.values
        .where((record) => !record.date.isBefore(floorCutoff))
        .toList();

    records.sort((a, b) => b.date.compareTo(a.date));
    return records;
  }

  /// Find an existing record id for the given date (by day precision).
  String? findRecordIdByDate(DateTime date) {
    final box = _ensureBoxReady();
    for (final key in box.keys) {
      final record = box.get(key);
      if (record != null && _isSameDay(record.date, date)) {
        return record.id;
      }
    }
    return null;
  }

  Box<DailyRecord> _ensureBoxReady() {
    if (!_initialized) {
      throw StateError('StorageService.init() must be called before use.');
    }
    return _box;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

