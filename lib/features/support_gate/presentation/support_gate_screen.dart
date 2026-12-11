import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/support_links.dart';
import '../data/support_gate_store.dart';

/// شاشة دعم الحسابات: الدعم طوعي ما دام kSupportGateRequired = false.
class SupportGateScreen extends StatefulWidget {
  const SupportGateScreen({super.key});

  @override
  State<SupportGateScreen> createState() => _SupportGateScreenState();
}

class _SupportGateScreenState extends State<SupportGateScreen> {
  static const Color _skyTop = Color(0xFF8ECDF7);
  static const Color _cream = Color(0xFFFFF8E6);
  static const Color _deepTeal = Color(0xFF1F6F78);
  static const Color _gold = Color(0xFFF2B93B);

  final Set<int> _opened = <int>{};
  Timer? _timer;
  bool _canContinue = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _open(int index) async {
    final link = kSupportLinks[index];
    final uri = Uri.tryParse(link.url);
    var launched = false;
    if (uri != null) {
      try {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        launched = false;
      }
    }
    if (!mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر فتح الرابط، تأكد من الاتصال بالإنترنت')),
      );
      return;
    }
    setState(() => _opened.add(index));
    if (_opened.length == kSupportLinks.length) {
      _timer?.cancel();
      _timer = Timer(const Duration(seconds: 5), () {
        if (mounted) setState(() => _canContinue = true);
      });
    }
  }

  Future<void> _continue() async {
    await SupportGateStore.markDone();
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final allOpened = _opened.length == kSupportLinks.length;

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
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              children: [
                SizedBox(
                  height: 110,
                  child: Image.asset(
                    'assets/branding/logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.favorite_rounded,
                      size: 64,
                      color: _gold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'التطبيق مجاني بالكامل لوجه الله؛ نتمنى دعمكم بالاشتراك في '
                  'حسابات المطوّر تقديراً للجهود المبذولة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'AmiriQuran',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _deepTeal,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'الدعم اختياري، ويمكنك التخطي والدخول مباشرة.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, height: 1.6, color: _deepTeal),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    itemCount: kSupportLinks.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final link = kSupportLinks[index];
                      final done = _opened.contains(index);
                      return Material(
                        color: Colors.white,
                        elevation: 2,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => _open(index),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: _deepTeal.withAlpha(30),
                                  child: Icon(link.icon, color: _deepTeal),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        link.title,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: _deepTeal,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        link.subtitle,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  done
                                      ? Icons.check_circle_rounded
                                      : Icons.open_in_new_rounded,
                                  color: done ? Colors.green : _gold,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _canContinue ? _continue : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: _deepTeal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      allOpened && !_canContinue
                          ? 'لحظة من فضلك...'
                          : 'تمت المتابعة، افتح التطبيق',
                      style: const TextStyle(fontSize: 17),
                    ),
                  ),
                ),
                if (!kSupportGateRequired)
                  TextButton(
                    onPressed: _continue,
                    child: const Text('تخطّي'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
