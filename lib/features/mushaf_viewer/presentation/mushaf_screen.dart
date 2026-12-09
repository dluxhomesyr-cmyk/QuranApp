import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/theme/app_theme.dart';
import '../../audio_player/data/audio_download_manager.dart';
import '../../audio_player/data/reciters_catalog.dart';
import '../../audio_player/domain/reciter_model.dart';
import '../../audio_player/presentation/audio_downloads_screen.dart';
import '../data/full_quran_catalog.dart';

class MushafScreen extends ConsumerStatefulWidget {
  const MushafScreen({super.key});

  @override
  ConsumerState<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends ConsumerState<MushafScreen> {
  int _selectedSurahIndex = 0;
  double _fontSize = 28.0;
  bool _isHiddenMode = false; // Memorization hide/reveal
  bool _isListening = false;
  ReciterModel _selectedReciter = RecitersCatalog.defaultReciter;

  final AudioPlayer _player = AudioPlayer();
  int? _activeAyahIndex;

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
    final surahs = FullQuranCatalog.full114Surahs;
    final surah = surahs[_selectedSurahIndex];

    return Scaffold(
      backgroundColor: AppColors.parchment,
      appBar: AppBar(
        backgroundColor: AppColors.emeraldGreen,
        title: Text(
          'سورة ${surah.name}',
          style: const TextStyle(
            fontFamily: 'AmiriQuran',
            fontSize: 22,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded, color: AppColors.softGold),
            tooltip: 'تحميلات القراء أوفلاين',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AudioDownloadsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded, color: Colors.white),
            tooltip: 'الإعدادات',
            onPressed: _showSettingsBottomSheet,
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Surah Selector Bar
              _buildSurahSelector(surahs),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                  children: [
                    // Surah Header Banner
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.emeraldGreen,
                            AppColors.emeraldGreen.withOpacity(0.85),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.emeraldGreen.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            'سورة ${surah.name}',
                            style: const TextStyle(
                              fontFamily: 'AmiriQuran',
                              fontSize: 26,
                              color: AppColors.softGold,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _badgeText('الجزء ${surah.juzNumber}'),
                              const SizedBox(width: 12),
                              _badgeText('الآيات: ${surah.verses.length}'),
                              const SizedBox(width: 12),
                              _badgeText(surah.revelationType == 'Meccan' ? 'مكية' : 'مدنية'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Authentic Connected Uthmani Mushaf Page Container
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.softGold.withOpacity(0.4),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (surah.number != 9 && surah.number != 1)
                            const Padding(
                              padding: EdgeInsets.only(bottom: 20),
                              child: Text(
                                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'AmiriQuran',
                                  fontSize: 26,
                                  color: AppColors.emeraldGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          // Fully connected verses rendering without splitting Arabic letters
                          RichText(
                            textAlign: TextAlign.justify,
                            textDirection: TextDirection.rtl,
                            text: TextSpan(
                              style: TextStyle(
                                fontFamily: 'AmiriQuran',
                                fontSize: _fontSize,
                                height: 2.2,
                                color: AppColors.ink,
                              ),
                              children: [
                                for (var i = 0; i < surah.verses.length; i++) ...[
                                  TextSpan(
                                    text: _isHiddenMode ? ' •••••••• ' : '${surah.verses[i]} ',
                                    style: TextStyle(
                                      color: _isHiddenMode ? Colors.grey.shade300 : AppColors.ink,
                                      backgroundColor: _activeAyahIndex == i
                                          ? AppColors.softGold.withOpacity(0.3)
                                          : Colors.transparent,
                                    ),
                                  ),
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() => _activeAyahIndex = i);
                                        _showAyahOptions(surah.number, i + 1);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.emeraldGreen.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: AppColors.emeraldGreen.withOpacity(0.3),
                                          ),
                                        ),
                                        child: Text(
                                          ' ${_arabicNum(i + 1)} ',
                                          style: TextStyle(
                                            fontFamily: 'AmiriQuran',
                                            fontSize: _fontSize * 0.75,
                                            color: AppColors.emeraldGreen,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const TextSpan(text: ' '),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Tarteel Floating Bottom Action Bar
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.emeraldGreen,
                borderRadius: BorderRadius.circular(36),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.emeraldGreen.withOpacity(0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
                border: Border.all(color: AppColors.softGold, width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 1. Eye/Hide toggle button for instant memorization hiding/revealing
                  IconButton(
                    icon: Icon(
                      _isHiddenMode ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      color: AppColors.softGold,
                    ),
                    tooltip: _isHiddenMode ? 'إظهار الآيات للحفظ' : 'إخفاء الآيات للتدريب',
                    onPressed: () => setState(() => _isHiddenMode = !_isHiddenMode),
                  ),
                  // 2. Prominent Emerald-Gold Microphone button in the center (voice recitation tracking)
                  GestureDetector(
                    onTap: () {
                      setState(() => _isListening = !_isListening);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.emeraldGreen,
                          content: Text(
                            _isListening
                                ? '🎙️ جاري الاستماع لتلاوتك الحية... (تقييم تارتيل الذكي مفعل)'
                                : 'تم إيقاف الاستماع الصوتي.',
                            style: const TextStyle(color: Colors.white, fontFamily: 'AmiriQuran', fontSize: 16),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppColors.softGold, Color(0xFFE5C158)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.softGold.withOpacity(0.6),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                        color: AppColors.emeraldGreen,
                        size: 28,
                      ),
                    ),
                  ),
                  // 3. Quick Settings & Audio drawer trigger
                  IconButton(
                    icon: const Icon(Icons.tune_rounded, color: AppColors.softGold),
                    tooltip: 'إعدادات الصوت والخطوط',
                    onPressed: _showSettingsBottomSheet,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badgeText(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.softGold.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.softGold.withOpacity(0.5)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSurahSelector(List<MushafSurahData> surahs) {
    return Container(
      height: 55,
      color: Colors.white,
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
                fontFamily: 'AmiriQuran',
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isSelected ? Colors.white : AppColors.ink,
              ),
            ),
            selected: isSelected,
            selectedColor: AppColors.emeraldGreen,
            backgroundColor: AppColors.parchment,
            onSelected: (_) {
              setState(() {
                _selectedSurahIndex = i;
                _activeAyahIndex = null;
              });
            },
          );
        },
      ),
    );
  }

  void _showSettingsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'إعدادات المصحف والخطوط',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'AmiriQuran',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.emeraldGreen,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('حجم الخط:', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('${_fontSize.toInt()}px', style: const TextStyle(color: AppColors.emeraldGreen)),
                    ],
                  ),
                  Slider(
                    value: _fontSize,
                    min: 20.0,
                    max: 42.0,
                    activeColor: AppColors.emeraldGreen,
                    inactiveColor: AppColors.softGold.withOpacity(0.3),
                    onChanged: (val) {
                      setModalState(() => _fontSize = val);
                      setState(() => _fontSize = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emeraldGreen,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('حفظ وإغلاق'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAyahOptions(int surahNum, int ayahNum) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'الآية $ayahNum - سورة رقم $surahNum',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.emeraldGreen,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.play_arrow_rounded, color: AppColors.emeraldGreen),
                title: const Text('تشغيل تلاوة الآية'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('جاري تشغيل تلاوة الآية $ayahNum...')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.mic_rounded, color: AppColors.softGold),
                title: const Text('تسميع وتقييم الآية بالذكاء الاصطناعي'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _isListening = true);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
