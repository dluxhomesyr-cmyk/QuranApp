import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../domain/word_timing.dart';

/// وصول جدول word_timestamps (توقيت دقيق لكل كلمة إن توفّر).
class WordTimingLocalDataSource {
  /// يرجع null إن لم يوجد توقيت مخزّن لهذه الآية.
  Future<List<WordTiming>?> load(String reciterId, int surah, int ayah) async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      DbTables.wordTimestamps,
      columns: ['start_ms', 'end_ms'],
      where: 'reciter_id = ? AND surah = ? AND ayah = ?',
      whereArgs: [reciterId, surah, ayah],
      orderBy: 'word_index ASC',
    );
    if (rows.isEmpty) return null;
    return [
      for (final r in rows)
        WordTiming(
          startMs: (r['start_ms'] as num).toInt(),
          endMs: (r['end_ms'] as num).toInt(),
        ),
    ];
  }

  /// لاستيراد توقيتات دقيقة مستقبلاً (مثلاً من ملف JSON مرافق).
  Future<void> saveAll(
    String reciterId,
    int surah,
    int ayah,
    List<WordTiming> timings,
  ) async {
    final db = await DatabaseHelper.instance.database;
    final batch = db.batch();
    for (var i = 0; i < timings.length; i++) {
      batch.insert(
        DbTables.wordTimestamps,
        {
          'reciter_id': reciterId,
          'surah': surah,
          'ayah': ayah,
          'word_index': i,
          'start_ms': timings[i].startMs,
          'end_ms': timings[i].endMs,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }
}
