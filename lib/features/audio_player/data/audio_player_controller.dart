import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/quran/quran_meta.dart';
import '../domain/reciter_model.dart';
import 'audio_download_manager.dart';
import 'audio_preferences.dart';
import 'ayah_audio_urls.dart';
import 'reciters_catalog.dart';

/// مشغّل التلاوة: يشغّل آية بآية (من الملف المحمّل إن وُجد وإلا بالبث)،
/// ويدعم السرعة وتكرار الآية وتكرار المقطع المحدّد.
class AudioPlayerController extends ChangeNotifier {
  AudioPlayerController({
    required AudioDownloadManager downloads,
    AudioPreferences? prefs,
    AudioPlayer? player,
  })  : _downloads = downloads,
        _prefs = prefs ?? AudioPreferences(),
        _player = player ?? AudioPlayer() {
    _loadPrefs();
  }

  final AudioDownloadManager _downloads;
  final AudioPreferences _prefs;
  final AudioPlayer _player;

  ReciterModel _reciter = RecitersCatalog.defaultReciter;
  int _surah = 1;
  int _fromAyah = 1;
  int _toAyah = 7;
  int _currentAyah = 1;
  int _ayahRepeat = 1;
  int _rangeRepeat = 1;
  int _currentRepeat = 1;
  int _currentRangeRound = 1;
  double _speed = 1.0;
  bool _isPlaying = false;
  bool _isLoading = false;
  String? _error;

  /// يزداد عند كل إيقاف/بدء جديد لإلغاء الحلقة القديمة.
  int _token = 0;
  Completer<bool>? _pending;
  StreamSubscription<PlayerState>? _stateSub;

  ReciterModel get reciter => _reciter;
  int get surah => _surah;
  int get fromAyah => _fromAyah;
  int get toAyah => _toAyah;
  int get currentAyah => _currentAyah;
  int get ayahRepeat => _ayahRepeat;
  int get rangeRepeat => _rangeRepeat;
  int get currentRepeat => _currentRepeat;
  int get currentRangeRound => _currentRangeRound;
  double get speed => _speed;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get ayahCount => QuranMeta.ayahCountOf(_surah);

  static const List<double> speeds = [0.75, 1.0, 1.25];

  // ---------------------------------------------------------------------------
  // الإعدادات
  // ---------------------------------------------------------------------------

  Future<void> _loadPrefs() async {
    final data = await _prefs.load();
    _reciter = RecitersCatalog.byId(data.reciterId);
    _speed = speeds.contains(data.speed) ? data.speed : 1.0;
    _ayahRepeat = data.ayahRepeat.clamp(1, 10);
    _rangeRepeat = data.rangeRepeat.clamp(1, 10);
    notifyListeners();
  }

  Future<void> setReciter(ReciterModel reciter) async {
    if (reciter == _reciter) return;
    final wasPlaying = _isPlaying;
    final resumeAt = _currentAyah;
    await stop();
    _reciter = reciter;
    _error = null;
    notifyListeners();
    await _prefs.save(reciterId: reciter.id);
    if (wasPlaying) await play(startAyah: resumeAt);
  }

  Future<void> setSpeed(double speed) async {
    _speed = speed;
    notifyListeners();
    await _prefs.save(speed: speed);
    if (_isPlaying) await _player.setSpeed(speed);
  }

  Future<void> setAyahRepeat(int value) async {
    _ayahRepeat = value.clamp(1, 10);
    notifyListeners();
    await _prefs.save(ayahRepeat: _ayahRepeat);
  }

  Future<void> setRangeRepeat(int value) async {
    _rangeRepeat = value.clamp(1, 10);
    notifyListeners();
    await _prefs.save(rangeRepeat: _rangeRepeat);
  }

  /// يختار سورة جديدة ويعيد المقطع ليشمل السورة كلها.
  Future<void> selectSurah(int surah) async {
    await stop();
    _surah = surah;
    _fromAyah = 1;
    _toAyah = ayahCount;
    _currentAyah = 1;
    _error = null;
    notifyListeners();
  }

  void setRange(int from, int to) {
    final max = ayahCount;
    final f = from.clamp(1, max);
    final t = to.clamp(1, max);
    _fromAyah = f <= t ? f : t;
    _toAyah = f <= t ? t : f;
    if (_currentAyah < _fromAyah || _currentAyah > _toAyah) {
      _currentAyah = _fromAyah;
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // التشغيل
  // ---------------------------------------------------------------------------

  /// يبدأ التشغيل من [startAyah] (أو بداية المقطع).
  Future<void> play({int? startAyah}) async {
    await stop();
    final token = ++_token;
    _error = null;
    _isPlaying = true;
    _currentAyah = (startAyah ?? _fromAyah).clamp(_fromAyah, _toAyah);
    notifyListeners();
    unawaited(_run(token));
  }

  Future<void> pause() async {
    if (!_isPlaying) return;
    await _player.pause();
    _isPlaying = false;
    notifyListeners();
  }

  Future<void> resume() async {
    if (_isPlaying) return;
    if (_player.processingState == ProcessingState.idle) {
      await play(startAyah: _currentAyah);
      return;
    }
    _isPlaying = true;
    notifyListeners();
    unawaited(_player.play());
  }

  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      await pause();
    } else if (_token > 0 && _pending != null) {
      await resume();
    } else {
      await play(startAyah: _currentAyah);
    }
  }

  Future<void> next() async {
    if (_currentAyah >= _toAyah) return;
    await play(startAyah: _currentAyah + 1);
  }

  Future<void> previous() async {
    if (_currentAyah <= _fromAyah) {
      await play(startAyah: _fromAyah);
      return;
    }
    await play(startAyah: _currentAyah - 1);
  }

  Future<void> stop() async {
    _token++;
    final pending = _pending;
    _pending = null;
    if (pending != null && !pending.isCompleted) pending.complete(false);
    await _stateSub?.cancel();
    _stateSub = null;
    try {
      await _player.stop();
    } catch (_) {
      // لا شيء نفعله: المشغّل متوقف أصلاً.
    }
    _isPlaying = false;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _run(int token) async {
    _currentRangeRound = 1;
    var firstStart = _currentAyah;

    while (token == _token) {
      for (var ayah = firstStart; ayah <= _toAyah; ayah++) {
        for (var rep = 1; rep <= _ayahRepeat; rep++) {
          if (token != _token) return;
          _currentAyah = ayah;
          _currentRepeat = rep;
          notifyListeners();
          final ok = await _playOneAyah(ayah, token);
          if (!ok || token != _token) {
            if (token == _token) await _finish(token);
            return;
          }
        }
      }
      if (_currentRangeRound >= _rangeRepeat) break;
      _currentRangeRound++;
      firstStart = _fromAyah;
      notifyListeners();
    }

    if (token == _token) {
      _currentAyah = _fromAyah;
      await _finish(token);
    }
  }

  Future<void> _finish(int token) async {
    if (token != _token) return;
    _isPlaying = false;
    _isLoading = false;
    notifyListeners();
  }

  /// يشغّل آية واحدة وينتظر انتهاءها. يعيد false عند الخطأ أو الإلغاء.
  Future<bool> _playOneAyah(int ayah, int token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final localPath = await _downloads.localAyahPath(_reciter.id, _surah, ayah);
      final uri = localPath != null
          ? Uri.file(localPath)
          : Uri.parse(AyahAudioUrls.forAyah(_reciter, _surah, ayah));

      if (token != _token) return false;
      await _player.setAudioSource(AudioSource.uri(uri));
      await _player.setSpeed(_speed);
      if (token != _token) return false;

      final completer = Completer<bool>();
      _pending = completer;
      await _stateSub?.cancel();
      _stateSub = _player.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed &&
            !completer.isCompleted) {
          completer.complete(true);
        }
      });

      _isLoading = false;
      notifyListeners();
      unawaited(_player.play());

      final result = await completer.future;
      await _stateSub?.cancel();
      _stateSub = null;
      if (identical(_pending, completer)) _pending = null;
      return result;
    } catch (_) {
      if (token == _token) {
        _error = 'تعذّر تشغيل الصوت. تأكد من الإنترنت أو حمّل السورة للاستماع دون اتصال.';
        _isLoading = false;
        notifyListeners();
      }
      return false;
    }
  }

  @override
  void dispose() {
    _token++;
    _stateSub?.cancel();
    final pending = _pending;
    if (pending != null && !pending.isCompleted) pending.complete(false);
    _player.dispose();
    super.dispose();
  }
}
