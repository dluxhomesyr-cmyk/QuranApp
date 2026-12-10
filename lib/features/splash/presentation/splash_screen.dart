import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../support_gate/data/support_gate_store.dart';

/// شاشة الترحيب: شعار "غَرْسُ الهُدَى" بحركة دخول لطيفة، ثم الانتقال تلقائياً.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Color _skyTop = Color(0xFF8ECDF7);
  static const Color _cream = Color(0xFFFFF8E6);
  static const Color _deepTeal = Color(0xFF1F6F78);
  static const Color _gold = Color(0xFFF2B93B);

  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _scale = Tween<double>(begin: 0.6, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.7, curve: Curves.elasticOut),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.4, curve: Curves.easeOut),
    );
    _textFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.6, 1, curve: Curves.easeIn),
    );
    _start();
  }

  Future<void> _start() async {
    await _controller.forward();
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final needsSupport = await SupportGateStore.isNeeded();
    if (!mounted) return;
    context.go(needsSupport ? '/support' : '/');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logoWidth = size.width * 0.78;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_skyTop, _cream],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeTransition(
                opacity: _logoFade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Container(
                    width: logoWidth,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(48),
                      boxShadow: [
                        BoxShadow(
                          color: _gold.withAlpha(110),
                          blurRadius: 48,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/branding/logo.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.spa_rounded,
                        size: 120,
                        color: _deepTeal,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              FadeTransition(
                opacity: _textFade,
                child: const Text(
                  'ازرع في قلبك نورَ القرآن',
                  style: TextStyle(
                    fontFamily: 'AmiriQuran',
                    fontSize: 22,
                    color: _deepTeal,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FadeTransition(
                opacity: _textFade,
                child: const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: _gold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
