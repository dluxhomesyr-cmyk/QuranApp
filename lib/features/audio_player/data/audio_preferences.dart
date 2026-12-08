import 'package:shared_preferences/shared_preferences.dart';

class AudioPrefsData {
  const AudioPrefsData({
    this.reciterId,
    this.speed = 1.0,
    this.ayahRepeat = 1,
    this.rangeRepeat = 1,
  });

  final String? reciterId;
  final double speed;
  final int ayahRepeat;
  final int rangeRepeat;
}

/// حفظ تفضيلات المشغل (القارئ، السرعة، التكرار).
class AudioPreferences {
  static const String _kReciter = 'audio_reciter_id';
  static const String _kSpeed = 'audio_speed';
  static const String _kAyahRepeat = 'audio_ayah_repeat';
  static const String _kRangeRepeat = 'audio_range_repeat';

  Future<AudioPrefsData> load() async {
    final p = await SharedPreferences.getInstance();
    return AudioPrefsData(
      reciterId: p.getString(_kReciter),
      speed: p.getDouble(_kSpeed) ?? 1.0,
      ayahRepeat: p.getInt(_kAyahRepeat) ?? 1,
      rangeRepeat: p.getInt(_kRangeRepeat) ?? 1,
    );
  }

  Future<void> save({
    String? reciterId,
    double? speed,
    int? ayahRepeat,
    int? rangeRepeat,
  }) async {
    final p = await SharedPreferences.getInstance();
    if (reciterId != null) await p.setString(_kReciter, reciterId);
    if (speed != null) await p.setDouble(_kSpeed, speed);
    if (ayahRepeat != null) await p.setInt(_kAyahRepeat, ayahRepeat);
    if (rangeRepeat != null) await p.setInt(_kRangeRepeat, rangeRepeat);
  }
}
