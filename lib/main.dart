import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/database/database_helper.dart';
import 'core/theme/app_theme.dart';
import 'features/gamified_stages/presentation/stage_map_screen.dart';
import 'features/living_quran_tree/presentation/living_tree_screen.dart';
import 'features/mushaf_viewer/mushaf_screen.dart';
import 'features/mutashabihat_game/presentation/mutashabihat_screen.dart';
import 'main_shell.dart';

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const MainShell()),
    GoRoute(path: '/stages', builder: (context, state) => const StageMapScreen()),
    GoRoute(path: '/tree', builder: (context, state) => const LivingTreeScreen()),
    GoRoute(
      path: '/mutashabihat',
      builder: (context, state) => const MutashabihatScreen(),
    ),
    GoRoute(path: '/mushaf', builder: (context, state) => const MushafScreen()),
  ],
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database; // تهيئة القاعدة قبل تشغيل التطبيق
  runApp(const ProviderScope(child: QuranKidsApp()));
}

class QuranKidsApp extends StatelessWidget {
  const QuranKidsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'قرآني الصغير',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
