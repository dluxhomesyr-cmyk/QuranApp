enum DownloadStatus { notDownloaded, downloading, downloaded, failed }

/// حالة تحميل سورة لقارئ معيّن.
class SurahDownload {
  const SurahDownload({
    this.status = DownloadStatus.notDownloaded,
    this.totalFiles = 0,
    this.downloadedFiles = 0,
    this.fileProgress = 0,
  });

  final DownloadStatus status;
  final int totalFiles;
  final int downloadedFiles;

  /// تقدم الملف الجاري تحميله (0..1).
  final double fileProgress;

  bool get isDownloaded => status == DownloadStatus.downloaded;
  bool get isDownloading => status == DownloadStatus.downloading;
  bool get isFailed => status == DownloadStatus.failed;

  /// التقدم الكلي (0..1).
  double get progress {
    if (totalFiles <= 0) return 0;
    final v = (downloadedFiles + fileProgress) / totalFiles;
    if (v < 0) return 0;
    if (v > 1) return 1;
    return v;
  }

  SurahDownload copyWith({
    DownloadStatus? status,
    int? totalFiles,
    int? downloadedFiles,
    double? fileProgress,
  }) {
    return SurahDownload(
      status: status ?? this.status,
      totalFiles: totalFiles ?? this.totalFiles,
      downloadedFiles: downloadedFiles ?? this.downloadedFiles,
      fileProgress: fileProgress ?? this.fileProgress,
    );
  }
}
