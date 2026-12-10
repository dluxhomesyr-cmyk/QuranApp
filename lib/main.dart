import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/database/database_helper.dart';
import 'core/theme/app_theme.dart';
import 'features/gamified_stages/presentation/stage_map_screen.dart';
import 'features/mushaf_viewer/mushaf_screen.dart';
import 'features/splash/presentation/splash_screen.dart';
import 'features/support_gate/presentation/support_gate_screen.dart';
import 'main_shell.dart';

final GoRouter _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/support', builder: (context, state) => const SupportGateScreen()),
    GoRoute(path: '/', builder: (context, state) => const MainShell()),
    GoRoute(path: '/stages', builder: (context, state) => const StageMapScreen()),
    GoRoute(path: '/mushaf', builder: (context, state) => const MushafScreen()),
  ],
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database;
  runApp(const ProviderScope(child: GhirasHudaApp()));
}

class GhirasHudaApp extends StatelessWidget {
  const GhirasHudaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'غَرْسُ الهُدَى',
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
