import '../domain/reciter_model.dart';

/// بناء روابط ملفات الآيات (ملف mp3 لكل آية).
class AyahAudioUrls {
  AyahAudioUrls._();

  static const String baseUrl = 'https://everyayah.com/data';

  /// مثال: السورة 1 الآية 2 => 001002.mp3
  static String fileName(int surah, int ayah) =>
      '${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  static String forAyah(ReciterModel reciter, int surah, int ayah) =>
      '$baseUrl/${reciter.everyAyahFolder}/${fileName(surah, ayah)}';
}
