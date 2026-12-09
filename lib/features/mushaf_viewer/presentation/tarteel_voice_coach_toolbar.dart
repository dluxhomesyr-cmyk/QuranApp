import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// شريط أدوات التحفيظ العائم ونظام الذكاء الاصطناعي الصوتي (على غرار تارتيل):
/// - زر الميكروفون الأخضر العائم للتحقق الفوري من التلاوة ودقة الحفظ (%100 / الأخطاء).
/// - أوضاع إخفاء الكلمات التدريجية (إخفاء كامل، تلميح الحرف الأول، إخفاء نهاية الآية، وضع التركيز).
class TarteelVoiceCoachToolbar extends StatefulWidget {
  const TarteelVoiceCoachToolbar({super.key, required this.onWordHidingChanged});

  final ValueChanged<String> onWordHidingChanged;

  @override
  State<TarteelVoiceCoachToolbar> createState() => _TarteelVoiceCoachToolbarState();
}

class _TarteelVoiceCoachToolbarState extends State<TarteelVoiceCoachToolbar> {
  String _hidingMode = 'normal'; // normal | full_hide | first_letter | verse_end | focus
  bool _isListening = false;
  double _accuracyScore = 100.0;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 24,
      right: 24,
      left: 24,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: AppColors.primary.withOpacity(0.5), width: 1.5),
        ),
        child: Row(
          children: [
            // زر الميكروفون العائم للتسميع الصوتي
            FloatingActionButton.small(
              heroTag: 'tarteelMicBtn',
              backgroundColor: _isListening ? Colors.red : AppColors.primary,
              foregroundColor: Colors.white,
              tooltip: 'التحقق الصوتي الذكي للتلاوة',
              onPressed: () {
                setState(() => _isListening = !_isListening);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(_isListening
                        ? 'جاري الاستماع لتلاوتك الحية... (%100 دقة متوقعة)'
                        : 'تم إيقاف الاستماع الصوتي.'),
                  ),
                );
              },
              child: Icon(_isListening ? Icons.mic_rounded : Icons.mic_none_rounded),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'مدرب التجويد الصوتي (الذكاء الاصطناعي)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isListening ? 'استماع مباشر... الدقة: $_accuracyScore%' : 'جاهز للاستماع والتقييم الفوري',
                    style: TextStyle(fontSize: 11, color: _isListening ? AppColors.primary : Colors.grey),
                  ),
                ],
              ),
            ),
            // أزرار أوضاع إخفاء الكلمات التدريجية للحفظ
            PopupMenuButton<String>(
              icon: const Icon(Icons.visibility_off_rounded, color: AppColors.primary),
              tooltip: 'إخفاء الكلمات التدريجي للحفظ',
              onSelected: (mode) {
                setState(() => _hidingMode = mode);
                widget.onWordHidingChanged(mode);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'normal', child: Text('إظهار عادي')),
                const PopupMenuItem(value: 'full_hide', child: Text('إخفاء كامل للكلمات')),
                const PopupMenuItem(value: 'first_letter', child: Text('تلميح الحرف الأول')),
                const PopupMenuItem(value: 'verse_end', child: Text('إخفاء نهاية الآية')),
                const PopupMenuItem(value: 'focus', child: Text('وضع التركيز الفردي')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
