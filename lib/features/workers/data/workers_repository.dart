import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/storage/app_storage_paths.dart';

class WorkerRecord {
  const WorkerRecord({
    required this.id,
    required this.name,
    required this.jobTitle,
    required this.monthlySalary,
    required this.isActive,
    this.phone,
    this.photoPath,
  });

  final int id;
  final String name;
  final String jobTitle;
  final double monthlySalary;
  final bool isActive;
  final String? phone;
  final String? photoPath;

  factory WorkerRecord.fromMap(Map<String, Object?> row) => WorkerRecord(
    id: row['id']! as int,
    name: row['full_name']! as String,
    jobTitle: row['job_title']! as String,
    monthlySalary: (row['monthly_salary']! as num).toDouble(),
    isActive: (row['is_active']! as int) == 1,
    phone: row['phone'] as String?,
    photoPath: row['photo_path'] as String?,
  );
}

class AttendanceRecord {
  const AttendanceRecord({required this.status, this.note});
  final String status;
  final String? note;
}

class WorkersRepository {
  WorkersRepository(this._database, this._paths);

  final AppDatabase _database;
  final AppStoragePaths _paths;
  static const Uuid _uuid = Uuid();
  Database get _db => _database.raw;

  Future<List<WorkerRecord>> listWorkers({bool includeInactive = false}) async {
    final rows = await _db.query(
      'workers',
      where: includeInactive ? null : 'is_active = 1',
      orderBy: 'full_name COLLATE NOCASE',
    );
    return rows.map(WorkerRecord.fromMap).toList();
  }

  Future<void> saveWorker({
    int? id,
    required String name,
    required String jobTitle,
    required double monthlySalary,
    String? phone,
    String? photoPath,
  }) async {
    final now = DateTime.now().toIso8601String();
    final values = <String, Object?>{
      'full_name': name.trim(),
      'job_title': jobTitle.trim(),
      'monthly_salary': monthlySalary,
      'phone': phone?.trim().isEmpty == true ? null : phone?.trim(),
      'photo_path': photoPath,
      'updated_at': now,
    };
    if (id == null) {
      values['created_at'] = now;
      await _db.insert('workers', values);
    } else {
      await _db.update('workers', values, where: 'id = ?', whereArgs: [id]);
    }
  }

  Future<void> setActive(int id, bool active) => _db.update(
    'workers',
    {
      'is_active': active ? 1 : 0,
      'updated_at': DateTime.now().toIso8601String(),
    },
    where: 'id = ?',
    whereArgs: [id],
  );

  Future<String> savePhoto(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists())
      throw const FileSystemException('Selected photo does not exist');
    final ext = p.extension(sourcePath).toLowerCase();
    final target = File(
      p.join(
        _paths.workerImagesDir.path,
        '${_uuid.v4()}${ext.isEmpty ? '.jpg' : ext}',
      ),
    );
    await source.copy(target.path);
    return target.path;
  }

  Future<Map<String, AttendanceRecord>> attendanceForMonth(
    DateTime month,
  ) async {
    final start = DateTime(
      month.year,
      month.month,
      1,
    ).toIso8601String().substring(0, 10);
    final end = DateTime(
      month.year,
      month.month + 1,
      1,
    ).toIso8601String().substring(0, 10);
    final rows = await _db.query(
      'worker_attendance',
      where: 'attendance_date >= ? AND attendance_date < ?',
      whereArgs: [start, end],
    );
    return {
      for (final row in rows)
        '${row['worker_id']}:${row['attendance_date']}': AttendanceRecord(
          status: row['status']! as String,
          note: row['note'] as String?,
        ),
    };
  }

  Future<void> recordAttendance({
    required int workerId,
    required DateTime date,
    required String status,
    String? note,
  }) async {
    final day = DateTime(
      date.year,
      date.month,
      date.day,
    ).toIso8601String().substring(0, 10);
    await _db.insert('worker_attendance', {
      'worker_id': workerId,
      'attendance_date': day,
      'status': status,
      'note': note?.trim().isEmpty == true ? null : note?.trim(),
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> absentDays(int workerId, DateTime month) async {
    final start = DateTime(
      month.year,
      month.month,
      1,
    ).toIso8601String().substring(0, 10);
    final end = DateTime(
      month.year,
      month.month + 1,
      1,
    ).toIso8601String().substring(0, 10);
    final rows = await _db.rawQuery(
      '''SELECT COUNT(*) AS count FROM worker_attendance
      WHERE worker_id = ? AND status = 'absent' AND attendance_date >= ? AND attendance_date < ?''',
      [workerId, start, end],
    );
    return (rows.first['count']! as int);
  }
}
