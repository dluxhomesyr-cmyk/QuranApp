import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/reciter_model.dart';
import '../domain/surah_download.dart';
import 'ayah_audio_urls.dart';
import 'downloads_local_data_source.dart';

/// يدير تنزيل صوتيات السور (ملف لكل آية) إلى ذاكرة التطبيق للعمل دون إنترنت.
///
/// - مصدر الحقيقة لوجود الملفات هو القرص؛ قاعدة البيانات تسجّل الحالة فقط.
/// - يكتب الملف إلى `.part` ثم يعيد تسميته، فلا تبقى ملفات ناقصة صالحة بالخطأ.
/// - يدعم الإلغاء (CancelToken) والاستئناف (يتخطى الملفات المكتملة).
class AudioDownloadManager extends ChangeNotifier {
  AudioDownloadManager({Dio? dio, DownloadsLocalDataSource? store})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 45),
            )),
        _store = store ?? DownloadsLocalDataSource();

  final Dio _dio;
  final DownloadsLocalDataSource _store;

  final Map<String, SurahDownload> _states = {};
  final Map<String, CancelToken> _tokens = {};

  static String key(String reciterId, int surah) => '$reciterId:$surah';

  SurahDownload stateOf(String reciterId, int surah) =>
      _states[key(reciterId, surah)] ?? const SurahDownload();

  // ---------------------------------------------------------------------------
  // المسارات
  // ---------------------------------------------------------------------------

  Future<String> _surahDirPath(String reciterId, int surah) async {
    final base = await getApplicationDocumentsDirectory();
    return '${base.path}/quran_audio/$reciterId/$surah';
  }

  /// مسار ملف الآية المحمّل، أو null إن لم يكن موجوداً.
  Future<String?> localAyahPath(String reciterId, int surah, int ayah) async {
    try {
      final dir = await _surahDirPath(reciterId, surah);
      final file = File('$dir/${AyahAudioUrls.fileName(surah, ayah)}');
      if (await file.exists() && await file.length() > 0) return file.path;
    } catch (_) {
      // أي خطأ في القرص => نعتبر الملف غير موجود ونعود للبث.
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // الحالة
  // ---------------------------------------------------------------------------

  /// يعيد حساب الحالة من القرص (يلتقط الحذف اليدوي/مسح الذاكرة).
  Future<void> refresh(String reciterId, int surah, int ayahCount) async {
    final k = key(reciterId, surah);
    if (_tokens.containsKey(k)) return; // تحميل جارٍ

    final dir = await _surahDirPath(reciterId, surah);
    var present = 0;
    var bytes = 0;
    for (var ayah = 1; ayah <= ayahCount; ayah++) {
      final f = File('$dir/${AyahAudioUrls.fileName(surah, ayah)}');
      if (await f.exists()) {
        final len = await f.length();
        if (len > 0) {
          present++;
          bytes += len;
        }
      }
    }

    final complete = ayahCount > 0 && present == ayahCount;
    final state = SurahDownload(
      status:
          complete ? DownloadStatus.downloaded : DownloadStatus.notDownloaded,
      totalFiles: ayahCount,
      downloadedFiles: present,
    );
    _states[k] = state;
    notifyListeners();
    await _store.upsert(
      reciterId: reciterId,
      surah: surah,
      state: state,
      sizeBytes: bytes,
      localDir: dir,
    );
  }

  // ---------------------------------------------------------------------------
  // التحميل
  // ---------------------------------------------------------------------------

  Future<void> downloadSurah({
    required ReciterModel reciter,
    required int surah,
    required int ayahCount,
  }) async {
    final k = key(reciter.id, surah);
    if (_tokens.containsKey(k) || ayahCount <= 0) return;

    final token = CancelToken();
    _tokens[k] = token;

    var done = 0;
    var bytes = 0;
    String? dirPath;

    void publish(DownloadStatus status, {double fileProgress = 0}) {
      _states[k] = SurahDownload(
        status: status,
        totalFiles: ayahCount,
        downloadedFiles: done,
        fileProgress: fileProgress,
      );
      notifyListeners();
    }

    publish(DownloadStatus.downloading);

    try {
      dirPath = await _surahDirPath(reciter.id, surah);
      final dir = Directory(dirPath);
      if (!await dir.exists()) await dir.create(recursive: true);

      for (var ayah = 1; ayah <= ayahCount; ayah++) {
        final target = File('$dirPath/${AyahAudioUrls.fileName(surah, ayah)}');

        if (await target.exists() && await target.length() > 0) {
          done++;
          bytes += await target.length();
          publish(DownloadStatus.downloading);
          continue;
        }

        final partPath = '${target.path}.part';
        try {
          await _dio.download(
            AyahAudioUrls.forAyah(reciter, surah, ayah),
            partPath,
            cancelToken: token,
            onReceiveProgress: (received, total) {
              if (total > 0) {
                publish(DownloadStatus.downloading,
                    fileProgress: received / total);
              }
            },
          );
          await File(partPath).rename(target.path);
        } catch (_) {
          final part = File(partPath);
          if (await part.exists()) await part.delete();
          rethrow;
        }

        done++;
        bytes += await target.length();
        publish(DownloadStatus.downloading);
      }

      publish(DownloadStatus.downloaded);
      await _store.upsert(
        reciterId: reciter.id,
        surah: surah,
        state: _states[k]!,
        sizeBytes: bytes,
        localDir: dirPath,
      );
    } on DioException catch (e) {
      final cancelled = CancelToken.isCancel(e);
      publish(cancelled ? DownloadStatus.notDownloaded : DownloadStatus.failed);
      await _store.upsert(
        reciterId: reciter.id,
        surah: surah,
        state: _states[k]!,
        sizeBytes: bytes,
        localDir: dirPath,
      );
    } catch (_) {
      publish(DownloadStatus.failed);
    } finally {
      _tokens.remove(k);
    }
  }

  void cancel(String reciterId, int surah) {
    _tokens[key(reciterId, surah)]?.cancel('user_cancelled');
  }

  /// يحذف ملفات السورة المحمّلة لتحرير المساحة.
  Future<void> deleteSurah(String reciterId, int surah) async {
    cancel(reciterId, surah);
    final k = key(reciterId, surah);
    try {
      final dir = Directory(await _surahDirPath(reciterId, surah));
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {
      // نتجاهل: سيُعاد حساب الحالة من القرص عند refresh.
    }
    final previous = _states[k];
    _states[k] = SurahDownload(totalFiles: previous?.totalFiles ?? 0);
    notifyListeners();
    await _store.delete(reciterId, surah);
  }

  @override
  void dispose() {
    for (final t in _tokens.values) {
      t.cancel('disposed');
    }
    _tokens.clear();
    super.dispose();
  }
}
