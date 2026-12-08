/// نموذج القارئ. مصادر الصوت: everyayah.com (ملف لكل آية، يسهّل التكرار والتظليل).
class ReciterModel {
  const ReciterModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.everyAyahFolder,
    this.isTeacherMushaf = false,
    this.note,
  });

  /// معرّف ثابت يُخزَّن في قاعدة البيانات والتفضيلات.
  final String id;
  final String nameAr;
  final String nameEn;

  /// اسم مجلد القارئ على everyayah.com.
  final String everyAyahFolder;

  /// يُظهر شارة «مصحف معلم» (ترديد خلف المعلم، مناسب للأطفال).
  final bool isTeacherMushaf;

  /// وصف قصير يظهر تحت الاسم.
  final String? note;

  @override
  bool operator ==(Object other) => other is ReciterModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
