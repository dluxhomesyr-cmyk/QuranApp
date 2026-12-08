/// أدوات مساعدة للنص العربي: إزالة التشكيل، توحيد الحروف للبحث، الأرقام.

final RegExp _diacritics = RegExp(
  r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06DC\u06DF-\u06E8\u06EA-\u06ED\u0640]',
);

/// يزيل التشكيل وعلامات الضبط القرآنية والتطويل.
String stripArabicDiacritics(String input) =>
    input.replaceAll(_diacritics, '');

/// يوحّد أشكال الألف والياء والتاء المربوطة ليصبح البحث متسامحاً.
String normalizeArabic(String input) {
  final s = stripArabicDiacritics(input)
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه');
  return s.trim().toLowerCase();
}

/// يحوّل رقماً إلى أرقام هندية-عربية (١٢٣).
String toArabicDigits(int n) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return n.toString().split('').map((c) {
    final v = int.tryParse(c);
    return v == null ? c : digits[v];
  }).join();
}
