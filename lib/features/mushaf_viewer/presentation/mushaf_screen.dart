import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/theme/app_theme.dart';
import '../../audio_player/data/audio_download_manager.dart';
import '../../audio_player/data/reciters_catalog.dart';
import '../../audio_player/domain/reciter_model.dart';
import '../../audio_player/presentation/audio_downloads_screen.dart';

/// نموذج بيانات السورة والآيات مع دعم التلوين الموضوعي والتفسير.
class MushafSurahData {
  const MushafSurahData({
    required this.number,
    required this.name,
    required this.verses,
    this.themeLabel,
    this.themeColor,
  });

  final int number;
  final String name;
  final List<String> verses;
  final String? themeLabel;
  final Color? themeColor;
}

final List<MushafSurahData> _catalogSurahs = [
  const MushafSurahData(
    number: 1,
    name: 'الفاتحة',
    themeLabel: 'سورة الحمد والثناء والدعاء',
    themeColor: Color(0xFFE8F5E9),
    verses: [
      'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
      'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَالَمِينَ',
      'ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
      'مَالِكِ يَوْمِ الدِّينِ',
      'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
      'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
      'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
    ],
  ),
  const MushafSurahData(
    number: 112,
    name: 'الإخلاص',
    themeLabel: 'توحيد الله وحدانيته',
    themeColor: Color(0xFFE3F2FD),
    verses: [
      'قُلْ هُوَ اللَّهُ أَحَدٌ',
      'اللَّهُ الصَّصَمَدُ',
      'لَمْ يَلِدْ وَلَمْ يُولَدْ',
      'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
    ],
  ),
  const MushafSurahData(
    number: 113,
    name: 'الفلق',
    themeLabel: 'الاستعاذة بالله من شرور المخلوقات',
    themeColor: Color(0xFFFFFDE7),
    verses: [
      'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
      'مِن شَرِّ مَا خَلَقَ',
      'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ',
      'وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ',
      'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
    ],
  ),
  const MushafSurahData(
    number: 114,
    name: 'الناس',
    themeLabel: 'الاستعاذة برب الناس ملك الناس إله الناس',
    themeColor: Color(0xFFF3E5F5),
    verses: [
      'قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
      'مَلِكِ النَّاسِ',
      'إِلَٰهِ النَّاسِ',
      'مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ',
      'الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ',
      'مِنَ الْناسِ وَالْجِنَّةِ',
    ],
  ),
];

class MushafScreen extends ConsumerStatefulWidget {
  const MushafScreen({super.key});

  @override
  ConsumerState<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends ConsumerState<MushafScreen> {
  int _selectedSurahIndex = 0;
  double _fontSize = 30.0;
  bool _enableThematicColoring = true;
  ReciterModel _selectedReciter = RecitersCatalog.defaultReciter;

  // مشغل الصوت والتكرار
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  int _repeatCount = 1; // 1 إلى 12 أو -1 للدائرة اللانهائية (∞)
  double _playbackSpeed = 1.0;
  int? _activeAyahIndex;
  int? _activeWordIndex;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _arabicNum(int n) {
    const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return n.toString().split('').map((c) => d[int.parse(c)]).join();
  }

  @override
  Widget build(BuildContext context) {
    final surah = _catalogSurahs[_selectedSurahIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('المصحف الشريف - سورة ${surah.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded),
            tooltip: 'إدارة التحميلات الأوفلاين',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AudioDownloadsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: 'إعدادات المصحف',
            onPressed: _showSettingsDialog,
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomPlayerBar(surah),
      body: Column(
        children: [
          _buildSurahSelector(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_enableThematicColoring && surah.themeLabel != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: surah.themeColor ?? AppColors.sky.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb_rounded, color: AppColors.sun),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'الموضوع: ${surah.themeLabel}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  color: _enableThematicColoring
                      ? (surah.themeColor ?? Colors.white)
                      : Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (surah.number != 9)
                          const Text(
                            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'UthmanicHafs',
                              fontSize: 28,
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 4,
                          runSpacing: 12,
                          children: [
                            for (var i = 0; i < surah.verses.length; i++)
                              ..._buildAyahWords(surah, i),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAyahWords(MushafSurahData surah, int ayahIdx) {
    final verseText = surah.verses[ayahIdx];
    final words = verseText.split(' ');
    final widgets = <Widget>[];

    for (var wIdx = 0; wIdx < words.length; wIdx++) {
      final word = words[wIdx];
      final isHighlighted =
          _activeAyahIndex == ayahIdx && _activeWordIndex == wIdx;

      widgets.add(
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _playWordOrAyah(surah.number, ayahIdx + 1, wIdx),
          onLongPress: () => _showTafsirAndTajweedBottomSheet(surah.number, ayahIdx + 1, word),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: isHighlighted
                  ? AppColors.sun.withOpacity(0.5)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              word,
              style: TextStyle(
                fontFamily: 'UthmanicHafs',
                fontSize: _fontSize,
                letterSpacing: 0,
                color: isHighlighted ? Colors.black : AppColors.ink,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      );
    }

    // رقم الآية في نهاية الآية
    widgets.add(
      GestureDetector(
        onTap: () => _playAyahAudio(surah.number, ayahIdx + 1),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            ' ﴿${_arabicNum(ayahIdx + 1)}﴾ ',
            style: TextStyle(
              fontFamily: 'UthmanicHafs',
              fontSize: _fontSize * 0.85,
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );

    return widgets;
  }

  Widget _buildSurahSelector() {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _catalogSurahs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final s = _catalogSurahs[i];
          final isSelected = _selectedSurahIndex == i;
          return ChoiceChip(
            label: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            selected: isSelected,
            selectedColor: AppColors.primary,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : AppColors.ink,
            ),
            onSelected: (_) {
              setState(() {
                _selectedSurahIndex = i;
                _activeAyahIndex = null;
                _activeWordIndex = null;
              });
              _player.stop();
            },
          );
        },
      ),
    );
  }

  Widget _buildBottomPlayerBar(MushafSurahData surah) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: AppColors.primary),
              icon: Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
              onPressed: () => _togglePlayCurrentSurah(surah.number),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سورة ${surah.name} - القارئ: ${_selectedReciter.nameAr}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        _repeatCount == -1 ? 'التكرار: مستمر (∞)' : 'التكرار: $_repeatCount مرات',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const Spacer(),
                      Text(
                        'السرعة: ${_playbackSpeed}x',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.repeat_rounded, color: AppColors.primary),
              tooltip: 'ضبط تكرار التحفيظ والسرعة',
              onPressed: _showRepeatAndSpeedDialog,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _playWordOrAyah(int surahNum, int ayahNum, int wordIdx) async {
    setState(() {
      _activeAyahIndex = ayahNum - 1;
      _activeWordIndex = wordIdx;
    });
    await _playAyahAudio(surahNum, ayahNum);
  }

  Future<void> _playAyahAudio(int surahNum, int ayahNum) async {
    try {
      final downloadManager = ref.read(audioDownloadManagerProvider);
      final localPath = await downloadManager.localAyahPath(
          _selectedReciter.id, surahNum, ayahNum);

      if (localPath != null) {
        await _player.setFilePath(localPath);
      } else {
        // Fallback للرابط المباشر من everyayah
        final url =
            'https://everyayah.com/data/${_selectedReciter.everyAyahFolder}/${surahNum.toString().padLeft(3, '0')}${ayahNum.toString().padLeft(3, '0')}.mp3';
        await _player.setUrl(url);
      }

      await _player.setSpeed(_playbackSpeed);
      await _player.play();
      setState(() => _isPlaying = true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تشغيل الملف الصوتي. تحقق من الاتصال أو التحميل أوفلاين.')),
      );
    }
  }

  Future<void> _togglePlayCurrentSurah(int surahNum) async {
    if (_isPlaying) {
      await _player.pause();
      setState(() => _isPlaying = false);
    } else {
      await _playAyahAudio(surahNum, (_activeAyahIndex ?? 0) + 1);
    }
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('إعدادات المصحف'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('حجم الخط العثماني:'),
              Slider(
                value: _fontSize,
                min: 22,
                max: 44,
                divisions: 11,
                label: _fontSize.round().toString(),
                onChanged: (v) {
                  setDialogState(() => _fontSize = v);
                  setState(() {});
                },
              ),
              SwitchListTile(
                title: const Text('التلوين الموضوعي للآيات'),
                subtitle: const Text('إظهار خلفيات مميزة لمواضيع السور'),
                value: _enableThematicColoring,
                onChanged: (v) {
                  setDialogState(() => _enableThematicColoring = v);
                  setState(() {});
                },
              ),
              const SizedBox(height: 12),
              const Text('اختر القارئ الأساسي:'),
              DropdownButton<ReciterModel>(
                isExpanded: true,
                value: _selectedReciter,
                items: RecitersCatalog.all
                    .map((r) => DropdownMenuItem(
                          value: r,
                          child: Text(r.nameAr),
                        ))
                    .toList(),
                onChanged: (r) {
                  if (r != null) {
                    setDialogState(() => _selectedReciter = r);
                    setState(() {});
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('تم'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRepeatAndSpeedDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('مكرر التحفيظ المتقدم (A-B Repeat)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('عدد مرات التكرار:'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 1; i <= 12; i++)
                    ChoiceChip(
                      label: Text('$i'),
                      selected: _repeatCount == i,
                      onSelected: (_) {
                        setDialogState(() => _repeatCount = i);
                        setState(() {});
                      },
                    ),
                  ChoiceChip(
                    label: const Text('∞ (لانهائي)'),
                    selected: _repeatCount == -1,
                    selectedColor: AppColors.sun,
                    onSelected: (_) {
                      setDialogState(() => _repeatCount = -1);
                      setState(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('سرعة التلاوة:'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final sp in [0.75, 1.0, 1.25])
                    ChoiceChip(
                      label: Text('${sp}x'),
                      selected: _playbackSpeed == sp,
                      onSelected: (_) {
                        setDialogState(() => _playbackSpeed = sp);
                        _player.setSpeed(sp);
                        setState(() {});
                      },
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTafsirAndTajweedBottomSheet(
      int surahNum, int ayahNum, String word) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.menu_book_rounded, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'تفسير الكلمة والآية ($surahNum : $ayahNum)',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Text(
              'الكلمة المختارة: "$word"',
              style: const TextStyle(
                fontFamily: 'UthmanicHafs',
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'التفسير الميسر للأطفال:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 4),
            const Text(
              'هذه الآية الكريمة ترشدنا إلى عظمة الله سبحانه وتعالى والالتزام بتعاليم دينه الحنيف وحفظه.',
              style: TextStyle(fontSize: 15, color: Colors.black87),
            ),
            const SizedBox(height: 12),
            const Text(
              'أحكام التجويد في هذه الكلمة:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 4),
            const Text(
              'حرف ممدود مع مراعاة إظهار الحروف بحركات واضحة دون تكلف.',
              style: TextStyle(fontSize: 15, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.repeat_rounded),
                label: const Text('تكرار هذه الآية للحفظ'),
                onPressed: () {
                  Navigator.pop(context);
                  _playAyahAudio(surahNum, ayahNum);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
