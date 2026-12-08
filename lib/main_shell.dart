import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/database/database_helper.dart';
import 'core/theme/app_theme.dart';

/// ملخص بسيط يظهر في الشاشة الرئيسية.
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
                    height: 110,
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
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.9,
                    children: [
                      _HomeCard(
                        title: 'خريطة المراحل',
                        subtitle: 'اجمع النجوم',
                        icon: Icons.map_rounded,
                        colors: const [AppColors.sky, Color(0xFF0288D1)],
                        onTap: () => context.push('/stages'),
                      ),
                      _HomeCard(
                        title: 'شجرة القرآن الحية',
                        subtitle: summary.maybeWhen(
                          data: (s) => 'مستوى ${s.treeLevel}',
                          orElse: () => 'اسقِها بالحفظ',
                        ),
                        icon: Icons.park_rounded,
                        colors: const [AppColors.leaf, Color(0xFF2E7D32)],
                        onTap: () => context.push('/tree'),
                      ),
                      _HomeCard(
                        title: 'لعبة المتشابهات',
                        subtitle: 'اختبر انتباهك',
                        icon: Icons.extension_rounded,
                        colors: const [AppColors.candy, Color(0xFFD81B60)],
                        onTap: () => context.push('/mutashabihat'),
                      ),
                      _HomeCard(
                        title: 'المصحف بدون إنترنت',
                        subtitle: 'اقرأ في أي وقت',
                        icon: Icons.menu_book_rounded,
                        colors: const [AppColors.orange, Color(0xFFEF6C00)],
                        onTap: () => context.push('/mushaf'),
                      ),
                    ],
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
          radius: 34,
          backgroundColor: AppColors.sun,
          child: Icon(Icons.face_rounded, size: 44, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('السلام عليكم', style: textTheme.bodyMedium),
              Text(summary.childName, style: textTheme.headlineSmall),
              if (summary.dueReviews > 0)
                Text(
                  'عندك ${summary.dueReviews} آيات للمراجعة اليوم',
                  style: textTheme.bodyMedium,
                ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 6),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star_rounded, color: AppColors.sun, size: 28),
              const SizedBox(width: 4),
              Text('${summary.stars}', style: textTheme.titleLarge),
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(28),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: colors,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 64, color: Colors.white),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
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
