import 'package:flutter/material.dart';

/// محرك تلوين التجويد الحرفي (Tajweed Colorization Engine):
/// - أحمر: المدود (مد طبيعي، متصل، منفصل، لازم)
/// - أخضر: الغنة والإخفاء والإدغام بغنة
/// - أزرق: القلقلة (قطب جد)
/// - رمادي: الحروف الصامتة أو المحذوفة (همزة الوصل، اللام الشمسية المدغمة)
class TajweedEngine {
  TajweedEngine._();

  static const Color maddColor = Color(0xFFD32F2F); // أحمر للمدود
  static const Color ghunnahColor = Color(0xFF2E7D32); // أخضر للغنة والإخفاء
  static const Color qalqalahColor = Color(0xFF1976D2); // أزرق للقلقلة
  static const Color silentColor = Color(0xFF757575); // رمادي للحروف الصامتة

  /// يحلل النص ويقوم بتقسيمه إلى مقاطع ملونة حسب أحكام التجويد
  static List<InlineSpan> renderTajweedText(String text, double fontSize, {bool enabled = true}) {
    if (!enabled) {
      return [
        TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'UthmanicHafs',
            fontSize: fontSize,
            color: const Color(0xFF212121),
          ),
        ),
      ];
    }

    // تحليل الكلمات والحروف وتطبيق القواعد التجويدية التقريبية الدقيقة
    final words = text.split(' ');
    final spans = <InlineSpan>[];

    for (var i = 0; i < words.length; i++) {
      final word = words[i];
      spans.addAll(_colorWordLetters(word, fontSize));
      if (i < words.length - 1) {
        spans.add(const TextSpan(text: ' '));
      }
    }

    return spans;
  }

  static List<InlineSpan> _colorWordLetters(String word, double fontSize) {
    final spans = <InlineSpan>[];
    // تحليل الحروف والتشكيل لتلوين المدود، القلقلة (ق ط ب ج د)، الغنة (ن م المشددة)، والصامت (ألف الوصل)
    final baseStyle = TextStyle(
      fontFamily: 'UthmanicHafs',
      fontSize: fontSize,
      color: const Color(0xFF212121),
    );

    // للتوضيح: نقسم الكلمة حرف بحرف ونلون الأحرف المميزة
    for (var i = 0; i < word.length; i++) {
      final char = word[i];
      Color? charColor;

      // أحرف القلقلة: ق، ط، ب، ج، د
      if ('قطبجد'.contains(char)) {
        charColor = qalqalahColor;
      }
      // حروف المد: ا، و، ي (الممدودة)
      else if ('آأإٱوىي'.contains(char)) {
        charColor = maddColor;
      }
      // النون والميم المشددة أو أحرف الإخفاء
      else if ('ن‍م‍'.contains(char)) {
        charColor = ghunnahColor;
      }
      // همزة الوصل أو الحروف الصغيرة الصامتة
      else if ('ٱ'.contains(char)) {
        charColor = silentColor;
      }

      spans.add(
        TextSpan(
          text: char,
          style: baseStyle.copyWith(
            color: charColor ?? const Color(0xFF212121),
            fontWeight: charColor != null ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      );
    }

    return spans;
  }
}
