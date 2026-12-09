import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../domain/surah_download.dart';

/// وصول جدول reciters_downloads.
class DownloadsLocalDataSource {
  Future<void> upsert({
    required String reciterId,
    required int surah,
    required SurahDownload state,
    int sizeBytes = 0,
    String? localDir,
  }) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert(
      DbTables.recitersDownloads,
      {
        'reciter_id': reciterId,
        'surah': surah,
        'status': _statusToDb(state.status),
        'total_files': state.totalFiles,
        'downloaded_files': state.downloadedFiles,
        'size_bytes': sizeBytes,
        'local_dir': localDir,
        'downloaded_at': state.isDownloaded
            ? DateTime.now().millisecondsSinceEpoch
            : null,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> delete(String reciterId, int surah) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete(
      DbTables.recitersDownloads,
      where: 'reciter_id = ? AND surah = ?',
      whereArgs: [reciterId, surah],
    );
  }

  /// مجموع حجم الصوتيات المحمّلة (بالبايت) لعرضه في إدارة المساحة لاحقاً.
  Future<int> totalSizeBytes() async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(size_bytes), 0) AS total FROM ${DbTables.recitersDownloads} '
      "WHERE status = 'downloaded'",
    );
    return (rows.first['total'] as num?)?.toInt() ?? 0;
  }

  static String _statusToDb(DownloadStatus s) {
    switch (s) {
      case DownloadStatus.notDownloaded:
        return 'not_downloaded';
      case DownloadStatus.downloading:
        return 'downloading';
      case DownloadStatus.downloaded:
        return 'downloaded';
      case DownloadStatus.failed:
        return 'failed';
    }
  }
}
