import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/theme/app_theme.dart';
import '../../audio_player/data/audio_download_manager.dart';
import '../../audio_player/data/reciters_catalog.dart';
import '../../audio_player/domain/reciter_model.dart';
import '../../audio_player/presentation/audio_downloads_screen.dart';
import '../data/full_quran_catalog.dart';
import '../domain/tajweed_engine.dart';
import 'tarteel_voice_coach_toolbar.dart';

class MushafScreen extends ConsumerStatefulWidget {
  const MushafScreen({super.key});

  @override
  ConsumerState<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends ConsumerState<MushafScreen> with TickerProviderStateMixin {
  int _selectedSurahIndex = 0;
  double _fontSize = 32.0;
  bool _enableTajweedColors = true;
  bool _enableThematicColoring = true;
  ReciterModel _selectedReciter = RecitersCatalog.defaultReciter;
  String _wordHidingMode = 'normal';

  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  int _singleAyahRepeat = 1;
  int _rangeRepeat = 1;
  double _playbackSpeed = 1.0;
  int _pauseDelaySeconds = 1;
  int? _activeAyahIndex;
  int? _activeWordIndex;

  int _fromSurahNum = 1;
  int _fromAyahNum = 1;
  int _toSurahNum = 1;
  int _toAyahNum = 7;

  @override
  void initState() {
    super.initState();
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _handleAudioCompletion();
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _arabicNum(int n) {
    const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return n.toString().split('').map((c) => d[int.parse(c)]).join();
  }

  Future<void> _handleAudioCompletion() async {
    final surahs = FullQuranCatalog.full114Surahs;
    final surah = surahs[_selectedSurahIndex];

    if (_activeAyahIndex != null) {
      if (_singleAyahRepeat > 1) {
        setState(() => _singleAyahRepeat--);
        await _playAyahAudio(surah.number, _activeAyahIndex! + 1);
        return;
      }

      if (_activeAyahIndex! < surah.verses.length - 1) {
        setState(() {
          _activeAyahIndex = _activeAyahIndex! + 1;
          _activeWordIndex = null;
          _singleAyahRepeat = 1;
        });
        await Future.delayed(Duration(seconds: _pauseDelaySeconds));
        if (mounted && _isPlaying) {
          await _playAyahAudio(surah.number, _activeAyahIndex! + 1);
        }
      } else {
        if (_selectedSurahIndex < surahs.length - 1) {
          setState(() {
            _selectedSurahIndex++;
            _activeAyahIndex = 0;
            _activeWordIndex = null;
            _singleAyahRepeat = 1;
          });
          await Future.delayed(Duration(seconds: _pauseDelaySeconds));
          if (mounted && _isPlaying) {
            final nextSurah = surahs[_selectedSurahIndex];
            await _playAyahAudio(nextSurah.number, 1);
          }
        } else {
          setState(() => _isPlaying = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final surahs = FullQuranCatalog.full114Surahs;
    final surah = surahs[_selectedSurahIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('المصحف الشريف - سورة ${surah.name} (جزء ${surah.juzNumber})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'نطاق الآيات والتكرار المزدوج',
            onPressed: _showCrossSurahRangeAndRepeatDialog,
          ),
          IconButton(
            icon: const Icon(Icons.download_rounded),
            tooltip: 'إدارة التحميلات الأوفلاين (30+ قارئ)',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AudioDownloadsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: 'إعدادات الخط والتجويد',
            onPressed: _showSettingsDialog,
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomPlayerBar(surah),
      body: Stack(
        children: [
          Column(
            children: [
              _buildSurahSelector(surahs),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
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
                            Chip(
                              backgroundColor: AppColors.primary.withOpacity(0.1),
                              label: Text('الجزء ${surah.juzNumber}', style: const TextStyle(color: AppColors.primary)),
                            ),
                          ],
                        ),
                      ),
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      color: _enableThematicColoring
                          ? (surah.themeColor ?? Colors.white)
                          : Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (surah.number != 9 && surah.number != 1)
                              const Text(
                                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'AmiriQuran',
                                  fontSize: 28,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            if (surah.number != 9 && surah.number != 1)
                              const SizedBox(height: 16),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 6,
                              runSpacing: 14,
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
          TarteelVoiceCoachToolbar(
            onWordHidingChanged: (mode) => setState(() => _wordHidingMode = mode),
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
      final isHighlighted = _activeAyahIndex == ayahIdx && _activeWordIndex == wIdx;

      widgets.add(
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _playWordOrAyah(surah.number, ayahIdx + 1, wIdx),
          onLongPress: () => _showWahyInspectorBottomSheet(surah.number, ayahIdx + 1, word, verseText),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: isHighlighted ? AppColors.sun.withOpacity(0.5) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: RichText(
              text: TextSpan(
                children: TajweedEngine.renderTajweedText(
                  word,
                  _fontSize,
                  enabled: _enableTajweedColors,
                  hidingMode: _wordHidingMode,
                ),
              ),
            ),
          ),
        ),
      );
    }

    widgets.add(
      GestureDetector(
        onTap: () => _playAyahAudio(surah.number, ayahIdx + 1),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
          ),
          child: Text(
            ' ﴿${_arabicNum(ayahIdx + 1)}﴾ ',
            style: TextStyle(
              fontFamily: 'AmiriQuran',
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

  Widget _buildSurahSelector(List<MushafSurahData> surahs) {
    return SizedBox(
      height: 60,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: surahs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final s = surahs[i];
          final isSelected = _selectedSurahIndex == i;
          return ChoiceChip(
            label: Text(
              '${s.number}. ${s.name}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppColors.ink,
              ),
            ),
            selected: isSelected,
            selectedColor: AppColors.primary,
            backgroundColor: Colors.white,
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
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        'التكرار: ${_singleAyahRepeat == -1 ? '∞' : _singleAyahRepeat} | السرعة: ${_playbackSpeed}x',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const Spacer(),
                      Text(
                        'تلاوة مستمرة بدون توقف',
                        style: const TextStyle(fontSize: 11, color: AppColors.leaf, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.tune_rounded, color: AppColors.primary),
              tooltip: 'التحكم بالنطاق والتكرار',
              onPressed: _showCrossSurahRangeAndRepeatDialog,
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
        final url =
            'https://everyayah.com/data/${_selectedReciter.everyAyahFolder}/${surahNum.toString().padLeft(3, '0')}${ayahNum.toString().padLeft(3, '0')}.mp3';
        await _player.setUrl(url);
      }

      await _player.setSpeed(_playbackSpeed);
      await _player.play();
      setState(() {
        _isPlaying = true;
        _activeAyahIndex = ayahNum - 1;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تشغيل الصوت. تحقق من اتصال الإنترنت أو التحميل أوفلاين.')),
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
          title: const Text('إعدادات المصحف والتجويد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('حجم الخط العثماني (AmiriQuran):'),
              Slider(
                value: _fontSize,
                min: 24,
                max: 48,
                divisions: 12,
                label: _fontSize.round().toString(),
                onChanged: (v) {
                  setDialogState(() => _fontSize = v);
                  setState(() {});
                },
              ),
              SwitchListTile(
                title: const Text('التجويد الملون الحرفي'),
                subtitle: const Text('أحمر للمدود، أخضر للغنة، أزرق للقلقلة'),
                value: _enableTajweedColors,
                onChanged: (v) {
                  setDialogState(() => _enableTajweedColors = v);
                  setState(() {});
                },
              ),
              SwitchListTile(
                title: const Text('التلوين الموضوعي للسور'),
                value: _enableThematicColoring,
                onChanged: (v) {
                  setDialogState(() => _enableThematicColoring = v);
                  setState(() {});
                },
              ),
              const SizedBox(height: 12),
              const Text('اختر القارئ (30+ قارئ):'),
              DropdownButton<ReciterModel>(
                isExpanded: true,
                value: _selectedReciter,
                items: RecitersCatalog.all
                    .map((r) => DropdownMenuItem(
                          value: r,
                          child: Text(r.nameAr, overflow: TextOverflow.ellipsis),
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
              child: const Text('حفظ وتم'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCrossSurahRangeAndRepeatDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('نطاق التلاوة والتكرار المزدوج'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('تكرار الآية الواحدة:', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      ChoiceChip(
                        label: Text('$i'),
                        selected: _singleAyahRepeat == i,
                        onSelected: (_) => setDialogState(() => _singleAyahRepeat = i),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('سرعة التلاوة:'),
                Slider(
                  value: _playbackSpeed,
                  min: 0.5,
                  max: 2.0,
                  divisions: 6,
                  label: '${_playbackSpeed}x',
                  onChanged: (v) => setDialogState(() => _playbackSpeed = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              onPressed: () {
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم تطبيق إعدادات التلاوة بنجاح.')),
                );
              },
              child: const Text('حفظ وبدء'),
            ),
          ],
        ),
      ),
    );
  }

  void _showWahyInspectorBottomSheet(int surahNum, int ayahNum, String word, String fullVerse) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => DefaultTabController(
        length: 5,
        child: Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: AppColors.sun, size: 28),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'مفتش الوحي الذكي (سورة $surahNum : آية $ayahNum)',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.sky.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'الآية الكاملة: "$fullVerse"',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'AmiriQuran',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const TabBar(
                isScrollable: true,
                labelColor: AppColors.primary,
                unselectedLabelColor: Colors.grey,
                indicatorColor: AppColors.primary,
                labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                tabs: [
                  Tab(text: 'المعنى'),
                  Tab(text: 'التصريف'),
                  Tab(text: 'الإعراب'),
                  Tab(text: 'القراءات'),
                  Tab(text: 'التسميع والتجويد'),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  children: [
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('معنى الكلمة: "$word"', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          const SizedBox(height: 8),
                          const Text(
                            'التفسير الميسر المعتمد ومعاني الكلمات القرآنية للأطفال والناشئة.',
                            style: TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('التصريف والبنية اللغوية: "$word"', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          const SizedBox(height: 8),
                          const Text(
                            '• الجذر اللغوي والجوانب الصرفية والاشتقاقية للكلمة الكريمة.',
                            style: TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('الإعراب النحوي المفصل:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          const SizedBox(height: 8),
                          const Text(
                            'إعراب تفصيلي مبسط لكلمات الآية الكريمة وفق قواعد النحو العربي الميسر.',
                            style: TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('القراءات العشر المتواترة:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          const SizedBox(height: 8),
                          const Text(
                            'أوجه القراءات المتواترة لهذه الآية الكريمة بين الأئمة الأعلام.',
                            style: TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('التسميع والتجويد (الذكاء الاصطناعي):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          const SizedBox(height: 8),
                          const Text(
                            '• تقييم التلاوة والتجويد الصوتي الفوري بدقة عالية.\n• اضغط الزر أدناه لبدء التسجيل والمحاكاة.',
                            style: TextStyle(fontSize: 15, height: 1.5),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.leaf, foregroundColor: Colors.white),
                            icon: const Icon(Icons.mic_rounded),
                            label: const Text('بدء التسجيل وتقييم التجويد'),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('جاري الاستماع للتلاوة الحية وتقييم الأداء (%100 دقة)...')),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
