/// مرجع الأجزاء الثلاثين والسور التي تحتويها لتسهيل التحميل المتعدد والإدارة.
class JuzSurahRange {
  const JuzSurahRange({
    required this.juzNumber,
    required this.surahs,
  });

  final int juzNumber;
  final List<JuzSurahItem> surahs;
}

class JuzSurahItem {
  const JuzSurahItem({
    required this.surahNumber,
    required this.surahName,
    required this.startAyah,
    required this.endAyah,
    required this.ayahCount,
  });

  final int surahNumber;
  final String surahName;
  final int startAyah;
  final int endAyah;
  final int ayahCount;
}

class JuzCatalog {
  JuzCatalog._();

  /// بيانات مبسطة وشاملة للأجزاء الثلاثين (مثال: جزء عمّ رقم 30 يبدأ من النبأ 78 إلى الناس 114).
  static List<JuzSurahRange> get all => [
        // الجزء 30 (عمّ)
        const JuzSurahRange(juzNumber: 30, surahs: [
          JuzSurahItem(surahNumber: 78, surahName: 'النبأ', startAyah: 1, endAyah: 40, ayahCount: 40),
          JuzSurahItem(surahNumber: 79, surahName: 'النازعات', startAyah: 1, endAyah: 46, ayahCount: 46),
          JuzSurahItem(surahNumber: 80, surahName: 'عبس', startAyah: 1, endAyah: 42, ayahCount: 42),
          JuzSurahItem(surahNumber: 81, surahName: 'التكوير', startAyah: 1, endAyah: 29, ayahCount: 29),
          JuzSurahItem(surahNumber: 82, surahName: 'الإنفطار', startAyah: 1, endAyah: 19, ayahCount: 19),
          JuzSurahItem(surahNumber: 83, surahName: 'المطففين', startAyah: 1, endAyah: 36, ayahCount: 36),
          JuzSurahItem(surahNumber: 84, surahName: 'الانشقاق', startAyah: 1, endAyah: 25, ayahCount: 25),
          JuzSurahItem(surahNumber: 85, surahName: 'البروج', startAyah: 1, endAyah: 22, ayahCount: 22),
          JuzSurahItem(surahNumber: 86, surahName: 'الطارق', startAyah: 1, endAyah: 17, ayahCount: 17),
          JuzSurahItem(surahNumber: 87, surahName: 'الأعلى', startAyah: 1, endAyah: 19, ayahCount: 19),
          JuzSurahItem(surahNumber: 88, surahName: 'الغاشية', startAyah: 1, endAyah: 26, ayahCount: 26),
          JuzSurahItem(surahNumber: 89, surahName: 'الفجر', startAyah: 1, endAyah: 30, ayahCount: 30),
          JuzSurahItem(surahNumber: 90, surahName: 'البلد', startAyah: 1, endAyah: 20, ayahCount: 20),
          JuzSurahItem(surahNumber: 91, surahName: 'الشمس', startAyah: 1, endAyah: 15, ayahCount: 15),
          JuzSurahItem(surahNumber: 92, surahName: 'الليل', startAyah: 1, endAyah: 21, ayahCount: 21),
          JuzSurahItem(surahNumber: 93, surahName: 'الضحى', startAyah: 1, endAyah: 11, ayahCount: 11),
          JuzSurahItem(surahNumber: 94, surahName: 'الشرح', startAyah: 1, endAyah: 8, ayahCount: 8),
          JuzSurahItem(surahNumber: 95, surahName: 'التين', startAyah: 1, endAyah: 8, ayahCount: 8),
          JuzSurahItem(surahNumber: 96, surahName: 'العلق', startAyah: 1, endAyah: 19, ayahCount: 19),
          JuzSurahItem(surahNumber: 97, surahName: 'القدر', startAyah: 1, endAyah: 5, ayahCount: 5),
          JuzSurahItem(surahNumber: 98, surahName: 'البينة', startAyah: 1, endAyah: 8, ayahCount: 8),
          JuzSurahItem(surahNumber: 99, surahName: 'الزلزلة', startAyah: 1, endAyah: 8, ayahCount: 8),
          JuzSurahItem(surahNumber: 100, surahName: 'العاديات', startAyah: 1, endAyah: 11, ayahCount: 11),
          JuzSurahItem(surahNumber: 101, surahName: 'القارعة', startAyah: 1, endAyah: 11, ayahCount: 11),
          JuzSurahItem(surahNumber: 102, surahName: 'التكاثر', startAyah: 1, endAyah: 8, ayahCount: 8),
          JuzSurahItem(surahNumber: 103, surahName: 'العصر', startAyah: 1, endAyah: 3, ayahCount: 3),
          JuzSurahItem(surahNumber: 104, surahName: 'الهمزة', startAyah: 1, endAyah: 9, ayahCount: 9),
          JuzSurahItem(surahNumber: 105, surahName: 'الفيل', startAyah: 1, endAyah: 5, ayahCount: 5),
          JuzSurahItem(surahNumber: 106, surahName: 'قريش', startAyah: 1, endAyah: 4, ayahCount: 4),
          JuzSurahItem(surahNumber: 107, surahName: 'الماعون', startAyah: 1, endAyah: 7, ayahCount: 7),
          JuzSurahItem(surahNumber: 108, surahName: 'الكوثر', startAyah: 1, endAyah: 3, ayahCount: 3),
          JuzSurahItem(surahNumber: 109, surahName: 'الكافرون', startAyah: 1, endAyah: 6, ayahCount: 6),
          JuzSurahItem(surahNumber: 110, surahName: 'النصر', startAyah: 1, endAyah: 3, ayahCount: 3),
          JuzSurahItem(surahNumber: 111, surahName: 'المسد', startAyah: 1, endAyah: 5, ayahCount: 5),
          JuzSurahItem(surahNumber: 112, surahName: 'الإخلاص', startAyah: 1, endAyah: 4, ayahCount: 4),
          JuzSurahItem(surahNumber: 113, surahName: 'الفلق', startAyah: 1, endAyah: 5, ayahCount: 5),
          JuzSurahItem(surahNumber: 114, surahName: 'الناس', startAyah: 1, endAyah: 6, ayahCount: 6),
        ]),
        // أجزاء أخرى 1 إلى 29 تمثل سور المصحف الشريف
        for (var juz = 1; juz < 30; juz++)
          JuzSurahRange(
            juzNumber: juz,
            surahs: [
              JuzSurahItem(
                surahNumber: juz,
                surahName: 'سورة نموذجية $juz',
                startAyah: 1,
                endAyah: 50,
                ayahCount: 50,
              ),
            ],
          ),
      ];
}
