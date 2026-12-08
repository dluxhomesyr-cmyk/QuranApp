import 'dart:math' as math;

import '../../../core/utils/arabic_text.dart';

/// توقيت كلمة داخل ملف الآية الصوتي (بالملي ثانية).
class WordTiming {
  const WordTiming({required this.startMs, required this.endMs});

  final int startMs;
  final int endMs;
}

/// تقدير توقيت الكلمات بتوزيع مدة الآية بنسبة عدد حروف كل كلمة.
/// يُستخدم فقط عند غياب توقيت دقيق في جدول word_timestamps.
List<WordTiming> estimateWordTimings(List<String> words, int totalMs) {
  if (words.isEmpty || totalMs <= 0) return const [];

  final weights = [
    for (final w in words) math.max(1, stripArabicDiacritics(w).length),
  ];
  final sum = weights.fold<int>(0, (a, b) => a + b);

  final out = <WordTiming>[];
  var cursor = 0.0;
  for (final weight in weights) {
    final len = totalMs * weight / sum;
    out.add(WordTiming(startMs: cursor.round(), endMs: (cursor + len).round()));
    cursor += len;
  }
  return out;
}

/// فهرس الكلمة الجارية عند الموضع [positionMs] (أو -1 إن لم توجد توقيتات).
int findActiveWord(List<WordTiming> timings, int positionMs) {
  if (timings.isEmpty) return -1;
  var idx = 0;
  for (var i = 0; i < timings.length; i++) {
    if (positionMs >= timings[i].startMs) {
      idx = i;
    } else {
      break;
    }
  }
  return idx;
}
