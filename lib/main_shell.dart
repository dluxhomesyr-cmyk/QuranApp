import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/database/database_helper.dart';
import 'core/theme/app_theme.dart';

class HomeSummary {
  const HomeSummary({
    required this.childName,
    required this.stars,
    required this.treeLevel,
    required this.dueReviews,
  });

  final String childName;
  final int stars;
  final int treeLevel;
  final int dueReviews;
}

final homeSummaryProvider = FutureProvider<HomeSummary>((ref) async {
  final db = DatabaseHelper.instance;
  final childId = await db.ensureDefaultChild();
  final name = await db.childName(childId);
  final stars = await db.totalStars(childId);
  final tree = await db.getTreeState(childId);
  final due = await db.dueReviewCount(childId);

  return HomeSummary(
    childName: name,
    stars: stars,
    treeLevel: (tree['growth_level'] as num?)?.toInt() ?? 1,
    dueReviews: due,
  );
});

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(homeSummaryProvider);

    final features = [
      {'title': 'المصحف الشريف', 'sub': 'قراءة وتدبر', 'icon': Icons.menu_book_rounded, 'route': '/mushaf', 'color': const Color(0xFF0288D1)},
      {'title': 'خريطة المراحل', 'sub': 'ألعاب صوتية', 'icon': Icons.map_rounded, 'route': '/stages', 'color': const Color(0xFF2E7D32)},
      {'title': 'شجرة القرآن الحية', 'sub': 'نمو وازهار', 'icon': Icons.park_rounded, 'route': '/tree', 'color': const Color(0xFF388E3C)},
      {'title': 'لعبة المتشابهات', 'sub': 'تدريب صوتي', 'icon': Icons.extension_rounded, 'route': '/mutashabihat', 'color': const Color(0xFFD81B60)},
      {'title': 'مصحف المعلم', 'sub': 'ترديد وتجويد', 'icon': Icons.record_voice_over_rounded, 'route': '/mushaf', 'color': const Color(0xFFEF6C00)},
      {'title': 'التجويد المصور', 'sub': 'أحكام التلاوة', 'icon': Icons.auto_awesome_rounded, 'route': '/mushaf', 'color': const Color(0xFF7B1FA2)},
      {'title': 'التفسير الميسر', 'sub': 'معاني الآيات', 'icon': Icons.lightbulb_rounded, 'route': '/mushaf', 'color': const Color(0xFF00838F)},
      {'title': 'الحفظ والتكرار', 'sub': 'تثبيت المحفوظ', 'icon': Icons.repeat_rounded, 'route': '/mushaf', 'color': const Color(0xFFAD1457)},
      {'title': 'مدرب التجويد', 'sub': 'ذكاء اصطناعي', 'icon': Icons.mic_rounded, 'route': '/mushaf', 'color': const Color(0xFFC2185B)},
      {'title': 'تحميلات القراء', 'sub': '30+ قارئ أوفلاين', 'icon': Icons.download_rounded, 'route': '/mushaf', 'color': const Color(0xFF512DA8)},
      {'title': 'اختبار الحفظ', 'sub': 'تقييم ذكي', 'icon': Icons.quiz_rounded, 'route': '/stages', 'color': const Color(0xFF1565C0)},
      {'title': 'التسميع الحر', 'sub': 'تسجيل وتلاوة', 'icon': Icons.keyboard_voice_rounded, 'route': '/mushaf', 'color': const Color(0xFF00695C)},
      {'title': 'التكرار المزدوج', 'sub': 'آيات ونطاق', 'icon': Icons.replay_rounded, 'route': '/mushaf', 'color': const Color(0xFFE65100)},
      {'title': 'نطاق من-إلى', 'sub': 'عبر السور', 'icon': Icons.swap_horiz_rounded, 'route': '/mushaf', 'color': const Color(0xFF4E342E)},
      {'title': 'تتبع الأخطاء', 'sub': 'سجل الأداء', 'icon': Icons.history_rounded, 'route': '/stages', 'color': const Color(0xFF37474F)},
      {'title': 'جدول المراجعة', 'sub': 'SRS الذكي', 'icon': Icons.calendar_today_rounded, 'route': '/stages', 'color': const Color(0xFF4527A0)},
      {'title': 'لوحة الولي', 'sub': 'متابعة الطفل', 'icon': Icons.supervisor_account_rounded, 'route': '/stages', 'color': const Color(0xFF283593)},
      {'title': 'دليل القراء', 'sub': 'الأصوات العذبة', 'icon': Icons.people_rounded, 'route': '/mushaf', 'color': const Color(0xFF0D47A1)},
      {'title': 'قاعدة نوراني', 'sub': 'أسس القراءة', 'icon': Icons.school_rounded, 'route': '/stages', 'color': const Color(0xFF1B5E20)},
      {'title': 'مقارنة الصوت', 'sub': 'محاكاة الشيخ', 'icon': Icons.graphic_eq_rounded, 'route': '/mushaf', 'color': const Color(0xFF827717)},
      {'title': 'معاني الكلمات', 'sub': 'مفردات القرآن', 'icon': Icons.book_rounded, 'route': '/mushaf', 'color': const Color(0xFFE65100)},
      {'title': 'التصريف الصرفي', 'sub': 'بنية الكلمة', 'icon': Icons.account_tree_rounded, 'route': '/mushaf', 'color': const Color(0xFF880E4F)},
      {'title': 'الإعراب النحوي', 'sub': 'قواعد النحو', 'icon': Icons.segment_rounded, 'route': '/mushaf', 'color': const Color(0xFF311B92)},
      {'title': 'القراءات العشر', 'sub': 'الروايات المتواترة', 'icon': Icons.all_inclusive_rounded, 'route': '/mushaf', 'color': const Color(0xFF004D40)},
      {'title': 'إخفاء الكلمات', 'sub': 'تدريب الحفظ', 'icon': Icons.visibility_off_rounded, 'route': '/mushaf', 'color': const Color(0xFF3E2723)},
      {'title': 'التجويد الملون', 'sub': 'أحكام الألوان', 'icon': Icons.palette_rounded, 'route': '/mushaf', 'color': const Color(0xFFB71C1C)},
      {'title': 'التلوين الموضوعي', 'sub': 'مواضيع السور', 'icon': Icons.color_lens_rounded, 'route': '/mushaf', 'color': const Color(0xFFF57F17)},
      {'title': 'جوم ونجوم', 'sub': 'هدايا التحفيز', 'icon': Icons.star_rounded, 'route': '/stages', 'color': const Color(0xFFFBC02D)},
      {'title': 'لوحة الشرف', 'sub': 'أبطال القرآن', 'icon': Icons.military_tech_rounded, 'route': '/tree', 'color': const Color(0xFFE65100)},
      {'title': 'المتشابهات الصوتي', 'sub': 'تحدي النظائر', 'icon': Icons.compare_arrows_rounded, 'route': '/mutashabihat', 'color': const Color(0xFF880E4F)},
      {'title': 'تفسير الجلالين', 'sub': 'أوفلاين كامل', 'icon': Icons.local_library_rounded, 'route': '/mushaf', 'color': const Color(0xFF006064)},
      {'title': 'الأربعين النووية', 'sub': 'حفظ الأحاديث', 'icon': Icons.format_quote_rounded, 'route': '/stages', 'color': const Color(0xFF1B5E20)},
      {'title': 'حصن المسلم', 'sub': 'الأذكار اليومية', 'icon': Icons.shield_rounded, 'route': '/stages', 'color': const Color(0xFF0D47A1)},
      {'title': 'قصص القرآن', 'sub': 'عبر ومواعظ', 'icon': Icons.auto_stories_rounded, 'route': '/stages', 'color': const Color(0xFF4A148C)},
      {'title': 'أذكار الصباح', 'sub': 'حصن الحافظ', 'icon': Icons.wb_sunny_rounded, 'route': '/stages', 'color': const Color(0xFFE65100)},
      {'title': 'إعدادات الحساب', 'sub': 'تخصيص التطبيق', 'icon': Icons.settings_rounded, 'route': '/stages', 'color': const Color(0xFF263238)},
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE1F5FE), AppColors.background],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                summary.when(
                  data: (s) => _Header(summary: s),
                  loading: () => const SizedBox(
                    height: 90,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) => const _Header(
                    summary: HomeSummary(
                      childName: 'بطلنا الصغير',
                      stars: 0,
                      treeLevel: 1,
                      dueReviews: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'أقسام ومميزات التطبيق (36 ميزة مستقلة):',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.95,
                    ),
                    itemCount: features.length,
                    itemBuilder: (context, index) {
                      final f = features[index];
                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => context.push(f['route'] as String),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                            border: Border.all(color: (f['color'] as Color).withOpacity(0.3), width: 1.5),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(f['icon'] as IconData, size: 32, color: f['color'] as Color),
                              const SizedBox(height: 6),
                              Text(
                                f['title'] as String,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                f['sub'] as String,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        const CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.sun,
          child: Icon(Icons.face_rounded, size: 36, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('السلام عليكم', style: textTheme.bodySmall),
              Text(summary.childName, style: textTheme.titleMedium),
              if (summary.dueReviews > 0)
                Text(
                  'المراجعات اليومية: ${summary.dueReviews}',
                  style: const TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star_rounded, color: AppColors.sun, size: 22),
              const SizedBox(width: 4),
              Text('${summary.stars}', style: textTheme.titleSmall),
            ],
          ),
        ),
      ],
    );
  }
}
