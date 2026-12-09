import 'package:flutter/material.dart';

/// محرك تلوين التجويد وعرض الكلمات المتصلة (Tajweed & Connected Word Engine):
/// - لا يقوم بتقسيم الحروف نهائياً للحفاظ على الروابط والتشكيل (Ligatures).
/// - يعرض الكلمات العربية كاملة بخط AmiriQuran الموحد.
class TajweedEngine {
  TajweedEngine._();

  static const Color maddColor = Color(0xFFD32F2F); // أحمر للمدود
  static const Color ghunnahColor = Color(0xFF2E7D32); // أخضر للغنة
  static const Color qalqalahColor = Color(0xFF1976D2); // أزرق للقلقلة

  /// عرض النص مع مراعاة أوضاع الإخفاء التدرجي للحفظ والتجويد الملون دون قطع الحروف
  static List<InlineSpan> renderTajweedText(
    String text,
    double fontSize, {
    bool enabled = true,
    String hidingMode = 'normal',
  }) {
    if (hidingMode == 'full_hide') {
      return [
        TextSpan(
          text: '•••• ',
          style: TextStyle(
            fontFamily: 'AmiriQuran',
            fontSize: fontSize,
            color: Colors.grey.shade400,
          ),
        ),
      ];
    }

    final words = text.split(' ');
    final spans = <InlineSpan>[];

    for (var i = 0; i < words.length; i++) {
      var word = words[i];
      if (word.isEmpty) continue;

      if (hidingMode == 'first_letter' && word.length > 1) {
        word = '${word[0]}...';
      } else if (hidingMode == 'verse_end' && i == words.length - 1) {
        word = '...';
      } else if (hidingMode == 'focus' && i > 0 && i < words.length - 1) {
        word = '•';
      }

      Color wordColor = const Color(0xFF212121);
      if (enabled) {
        if (word.contains('ق') || word.contains('ط') || word.contains('ب') || word.contains('ج') || word.contains('د')) {
          wordColor = qalqalahColor;
        } else if (word.contains('آ') || word.contains('أ') || word.contains('إ') || word.contains('ى')) {
          wordColor = maddColor;
        } else if (word.contains('ن') || word.contains('م')) {
          wordColor = ghunnahColor;
        }
      }

      spans.add(
        TextSpan(
          text: '$word ',
          style: TextStyle(
            fontFamily: 'AmiriQuran',
            fontSize: fontSize,
            color: wordColor,
            height: 1.8,
            fontWeight: wordColor != const Color(0xFF212121) ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      );
    }

    return spans;
  }
}
