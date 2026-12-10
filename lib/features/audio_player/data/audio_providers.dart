import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'audio_download_manager.dart';
import 'audio_player_controller.dart';

/// مدير التحميل المشترك بين المشغّل وشاشة التحميلات.
final audioDownloadManagerProvider =
    ChangeNotifierProvider<AudioDownloadManager>((ref) => AudioDownloadManager());

/// مشغّل التلاوة المشترك في التطبيق.
final audioPlayerControllerProvider =
    ChangeNotifierProvider<AudioPlayerController>((ref) {
  return AudioPlayerController(
    downloads: ref.read(audioDownloadManagerProvider),
  );
});
