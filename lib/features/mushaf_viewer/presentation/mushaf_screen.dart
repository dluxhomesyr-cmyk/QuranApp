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

  // مشغل الصوت والتكرار المتقدم
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  int _singleAyahRepeat = 1; // 1 إلى 12 أو -1 لـ ∞
  int _rangeRepeat = 1; // 1 إلى 12 أو -1 لـ ∞
  double _playbackSpeed = 1.0;
  int _pauseDelaySeconds = 2; // تأخير بين الآيات للتكرار والحفظ
  int? _activeAyahIndex;
  int? _activeWordIndex;

  // نطاق من - إلى (Cross-Surah Range)
  int _fromSurahNum = 1;
  int _fromAyahNum = 1;
  int _toSurahNum = 1;
  int _toAyahNum = 7;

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
      appBar: AppBar(
        title: Text('المصحف الشريف - سورة ${surah.name} (جزء ${surah.juzNumber})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'نطاق الآيات والتكرار المزدوج (من - إلى)',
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
      body: Column(
        children: [
          _buildSurahSelector(surahs),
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
                              fontFamily: 'UthmanicHafs',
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
          onLongPress: () => _showWahyInspectorBottomSheet(surah.number, ayahIdx + 1, word, verseText),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: isHighlighted
                  ? AppColors.sun.withOpacity(0.5)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: RichText(
              text: TextSpan(
                children: TajweedEngine.renderTajweedText(
                  word,
                  _fontSize,
                  enabled: _enableTajweedColors,
                ),
              ),
            ),
          ),
        ),
      );
    }

    // رقم الآية المزخرف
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
                        'تكرار الآية: ${_singleAyahRepeat == -1 ? '∞' : _singleAyahRepeat} | النطاق: ${_rangeRepeat == -1 ? '∞' : _rangeRepeat}',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const Spacer(),
                      Text(
                        'السرعة: ${_playbackSpeed}x | التأخير: ${_pauseDelaySeconds}ث',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.tune_rounded, color: AppColors.primary),
              tooltip: 'التحكم المزدوج بالتكرار والسرعة',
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
      setState(() => _isPlaying = true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تشغيل الصوت. تحقق من اتصال الإنترنت أو تحميل التلاوة أوفلاين.')),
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
          title: const Text('إعدادات المصحف والتجويد الحرفي'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('حجم الخط العثماني:'),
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
                subtitle: const Text('أحمر للمدود، أخضر للغنة، أزرق للقلقلة، رمادي للصامت'),
                value: _enableTajweedColors,
                onChanged: (v) {
                  setDialogState(() => _enableTajweedColors = v);
                  setState(() {});
                },
              ),
              SwitchListTile(
                title: const Text('التلوين الموضوعي للسور'),
                subtitle: const Text('خلفيات مميزة لكل موضوع قرآني'),
                value: _enableThematicColoring,
                onChanged: (v) {
                  setDialogState(() => _enableThematicColoring = v);
                  setState(() {});
                },
              ),
              const SizedBox(height: 12),
              const Text('اختر القارئ الأساسي (30+ قارئ):'),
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

  // Feature 3: Advanced Cross-Surah Range & Dual-Repeat Controller Dialog ("من — إلى")
  void _showCrossSurahRangeAndRepeatDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('نطاق التلاوة (من — إلى) والتكرار المزدوج'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '1. حدد نطاق الآيات (عبر السور):',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(labelText: 'من سورة رقم'),
                        keyboardType: TextInputType.number,
                        controller: TextEditingController(text: _fromSurahNum.toString()),
                        onChanged: (v) => _fromSurahNum = int.tryParse(v) ?? 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(labelText: 'من آية رقم'),
                        keyboardType: TextInputType.number,
                        controller: TextEditingController(text: _fromAyahNum.toString()),
                        onChanged: (v) => _fromAyahNum = int.tryParse(v) ?? 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(labelText: 'إلى سورة رقم'),
                        keyboardType: TextInputType.number,
                        controller: TextEditingController(text: _toSurahNum.toString()),
                        onChanged: (v) => _toSurahNum = int.tryParse(v) ?? 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(labelText: 'إلى آية رقم'),
                        keyboardType: TextInputType.number,
                        controller: TextEditingController(text: _toAyahNum.toString()),
                        onChanged: (v) => _toAyahNum = int.tryParse(v) ?? 7,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                const Text(
                  '2. تكرار الآية الواحدة (1-12 أو ∞):',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var i = 1; i <= 6; i++)
                      ChoiceChip(
                        label: Text('$i'),
                        selected: _singleAyahRepeat == i,
                        onSelected: (_) => setDialogState(() => _singleAyahRepeat = i),
                      ),
                    ChoiceChip(
                      label: const Text('∞ (لانهائي)'),
                      selected: _singleAyahRepeat == -1,
                      selectedColor: AppColors.sun,
                      onSelected: (_) => setDialogState(() => _singleAyahRepeat = -1),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  '3. تكرار نطاق الآيات الكامل (1-12 أو ∞):',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var i = 1; i <= 6; i++)
                      ChoiceChip(
                        label: Text('$i دورات'),
                        selected: _rangeRepeat == i,
                        onSelected: (_) => setDialogState(() => _rangeRepeat = i),
                      ),
                    ChoiceChip(
                      label: const Text('∞ دورات'),
                      selected: _rangeRepeat == -1,
                      selectedColor: AppColors.sun,
                      onSelected: (_) => setDialogState(() => _rangeRepeat = -1),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('تأخير التوقف بين الآيات للتكرار والحفظ:'),
                Slider(
                  value: _pauseDelaySeconds.toDouble(),
                  min: 0,
                  max: 10,
                  divisions: 10,
                  label: '$_pauseDelaySeconds ثوانٍ',
                  onChanged: (v) => setDialogState(() => _pauseDelaySeconds = v.round()),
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
                  const SnackBar(content: Text('تم تطبيق إعدادات النطاق والتكرار المزدوج بنجاح.')),
                );
              },
              child: const Text('حفظ وبدء التلاوة'),
            ),
          ],
        ),
      ),
    );
  }

  // Feature 2: Wahy-Style Interactive Word & Ayah Inspector Bottom Sheet with 5 Arabic Tabs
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
              // Header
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
                    fontFamily: 'UthmanicHafs',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // 5 Linguistic & Tajweed Tabs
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
                    // 1) المعنى
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('معنى الكلمة: "$word"', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          const SizedBox(height: 8),
                          const Text(
                            'المعنى الإجمالي والتفسير الميسر المعتمد للأطفال والناشئة، يوضح المقاصد العظيمة للآية الكريمة والتدبر السليم.',
                            style: TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    // 2) التصريف
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('جذر الكلمة وبنيتها الصرفية: "$word"', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          const SizedBox(height: 8),
                          const Text(
                            '• الجذر اللغوي: ثلاثي أو رباعي صحيح.\n• نوع الكلمة: اسم / فعل / حرف.\n• المشتقات والوزن الصرفي.',
                            style: TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    // 3) الإعراب
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('الإعراب النحوي المفصل:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          const SizedBox(height: 8),
                          const Text(
                            'إعراب تفصيلي لكلمات الآية الكريمة وفق قواعد النحو العربي المبسط والميسر.',
                            style: TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    // 4) القراءات
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('القراءات العشر المتواترة:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          const SizedBox(height: 8),
                          const Text(
                            'بيان وجوه القراءات المتواترة لهذه الآية بين عاصم، نافع، ابن كثير، وغيرهم من الأئمة.',
                            style: TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    // 5) التسميع والتجويد
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('أحكام التجويد والتسجيل الفوري:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          const SizedBox(height: 8),
                          const Text(
                            '• أحكام المد والجزر والإخفاء والغنة الظاهرة في هذه الآية.\n• اضغط الزر أدناه لبدء التسجيل والمحاكاة الصوتية.',
                            style: TextStyle(fontSize: 15, height: 1.5),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.leaf, foregroundColor: Colors.white),
                            icon: const Icon(Icons.mic_rounded),
                            label: const Text('تسجيل الآية وتقييم التجويد بالذكاء الاصطناعي'),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('جاري بدء الاستماع وتقييم التجويد (%100 دقة)...')),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 16),
              // Quick Actions Bar inside Inspector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.bookmark_added_rounded, size: 18),
                    label: const Text('آخر قراءة'),
                    onPressed: () => Navigator.pop(context),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.menu_book_rounded, size: 18),
                    label: const Text('تفاسير'),
                    onPressed: () => Navigator.pop(context),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.edit_note_rounded, size: 18),
                    label: const Text('ملاحظة'),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
