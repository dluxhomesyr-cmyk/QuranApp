import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../data/audio_download_manager.dart';
import '../data/reciters_catalog.dart';
import '../domain/juz_catalog.dart';
import '../domain/reciter_model.dart';

final audioDownloadManagerProvider =
    ChangeNotifierProvider((ref) => AudioDownloadManager());

class AudioDownloadsScreen extends ConsumerStatefulWidget {
  const AudioDownloadsScreen({super.key});

  @override
  ConsumerState<AudioDownloadsScreen> createState() =>
      _AudioDownloadsScreenState();
}

class _AudioDownloadsScreenState extends ConsumerState<AudioDownloadsScreen> {
  ReciterModel _selectedReciter = RecitersCatalog.defaultReciter;
  String _searchQuery = '';
  final Set<int> _selectedJuz = {}; // بحد أقصى 5 أجزاء
  bool _isDownloading = false;
  String _downloadStatusText = '';

  @override
  Widget build(BuildContext context) {
    final filteredReciters = RecitersCatalog.all.where((r) {
      if (_searchQuery.isEmpty) return true;
      return r.nameAr.contains(_searchQuery) ||
          r.nameEn.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة تحميل التلاوات أوفلاين'),
      ),
      body: Column(
        children: [
          // 1) اختيار القارئ مع شريط البحث
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '1. اختر القارئ المفضلة:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'ابحث عن القارئ بالاسم...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 90,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: filteredReciters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final r = filteredReciters[i];
                      final isSelected = r.id == _selectedReciter.id;
                      return ChoiceChip(
                        selected: isSelected,
                        label: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.nameAr,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : AppColors.ink,
                              ),
                            ),
                            if (r.isTeacherMushaf)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.sun,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'مصحف معلم',
                                  style: TextStyle(
                                      fontSize: 10, color: Colors.black87),
                                ),
                              ),
                          ],
                        ),
                        selectedColor: AppColors.primary,
                        backgroundColor: Colors.white,
                        onSelected: (_) {
                          setState(() => _selectedReciter = r);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // 2) قائمة الأجزاء الثلاثين (Multi-select بحد أقصى 5 أجزاء)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '2. حدد الأجزاء للتحميل (بحد أقصى 5 أجزاء):',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  'المحدد: ${_selectedJuz.length}/5',
                  style: TextStyle(
                    color: _selectedJuz.length > 5
                        ? Colors.red
                        : AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2.2,
              ),
              itemCount: 30,
              itemBuilder: (_, index) {
                final juzNum = index + 1;
                final isSelected = _selectedJuz.contains(juzNum);
                return FilterChip(
                  label: Text('الجزء $juzNum'),
                  selected: isSelected,
                  selectedColor: AppColors.sky,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        if (_selectedJuz.length >= 5) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'عذراً، الحد الأقصى للتحميل المتعدد هو 5 أجزاء في الدفعة الواحدة.'),
                            ),
                          );
                          return;
                        }
                        _selectedJuz.add(juzNum);
                      } else {
                        _selectedJuz.remove(juzNum);
                      }
                    });
                  },
                );
              },
            ),
          ),
          if (_isDownloading)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const LinearProgressIndicator(),
                  const SizedBox(height: 6),
                  Text(_downloadStatusText,
                      style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
          // زر بدء التحميل
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.download_rounded),
                label: Text(
                  _isDownloading
                      ? 'جاري تحميل الأجزاء المحددة...'
                      : 'تحميل الأجزاء المحددة (${_selectedJuz.length})',
                ),
                onPressed: _selectedJuz.isEmpty || _isDownloading
                    ? null
                    : _startBatchDownload,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startBatchDownload() async {
    setState(() {
      _isDownloading = true;
      _downloadStatusText = 'بدء تحميل الأجزاء المحددة بالتتابع...';
    });

    final manager = ref.read(audioDownloadManagerProvider);

    try {
      for (final juz in _selectedJuz) {
        final range = JuzCatalog.all.firstWhere(
          (j) => j.juzNumber == juz,
          orElse: () => JuzCatalog.all.last,
        );

        setState(() {
          _downloadStatusText = 'جاري تحميل الجزء $juz (${range.surahs.length} سورة)...';
        });

        for (final surahItem in range.surahs) {
          await manager.downloadSurah(
            reciter: _selectedReciter,
            surah: surahItem.surahNumber,
            ayahCount: surahItem.ayahCount,
          );
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم اكتمال تحميل الأجزاء المحددة بنجاح للعمل دون إنترنت!'),
          backgroundColor: AppColors.leaf,
        ),
      );
      setState(() {
        _selectedJuz.clear();
        _isDownloading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء التحميل: $e'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => _isDownloading = false);
    }
  }
}
