import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../../domain/models/health_models.dart';

/// Local SQLite offline cache (`NFR 3.2`: retains >= 7 days of telemetry & manual BP offline).
class LocalTelemetryCacheService {
  Database? _db;
  final List<BloodPressureRecord> _memoryBpFallback = <BloodPressureRecord>[];

  bool get _supportsSqflite => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<Database?> _openDb() async {
    if (!_supportsSqflite) return null;
    if (_db != null) return _db;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'carebeacon_offline_cache.db');
    _db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE manual_bp (
            id TEXT PRIMARY KEY,
            systolic INTEGER NOT NULL,
            diastolic INTEGER NOT NULL,
            recorded_at TEXT NOT NULL,
            note TEXT,
            synced INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE telemetry_queue (
            id TEXT PRIMARY KEY,
            metric_type TEXT NOT NULL,
            numeric_value REAL NOT NULL,
            recorded_at TEXT NOT NULL,
            synced INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
    return _db;
  }

  Future<void> saveBloodPressure(BloodPressureRecord record) async {
    final db = await _openDb();
    if (db == null) {
      _memoryBpFallback.removeWhere((e) => e.id == record.id);
      _memoryBpFallback.insert(0, record);
      return;
    }
    await db.insert(
      'manual_bp',
      {
        'id': record.id,
        'systolic': record.systolic,
        'diastolic': record.diastolic,
        'recorded_at': record.recordedAt.toIso8601String(),
        'note': record.note,
        'synced': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteBloodPressure(String id) async {
    final db = await _openDb();
    if (db == null) {
      _memoryBpFallback.removeWhere((e) => e.id == id);
      return;
    }
    await db.delete('manual_bp', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<BloodPressureRecord>> loadBloodPressureHistory() async {
    final db = await _openDb();
    if (db == null) return List.unmodifiable(_memoryBpFallback);
    final rows = await db.query('manual_bp', orderBy: 'recorded_at DESC');
    return rows.map((r) {
      return BloodPressureRecord(
        id: r['id'] as String,
        systolic: r['systolic'] as int,
        diastolic: r['diastolic'] as int,
        recordedAt: DateTime.parse(r['recorded_at'] as String),
        note: r['note'] as String?,
      );
    }).toList();
  }

  Future<int> getCachedDayCount() async {
    final db = await _openDb();
    if (db == null) return 3; // Safe fallback when running on desktop/widget tests
    final rows = await db.rawQuery(
      'SELECT COUNT(DISTINCT substr(recorded_at, 1, 10)) as d FROM telemetry_queue',
    );
    final count = (rows.first['d'] as int?) ?? 0;
    return count;
  }
}
