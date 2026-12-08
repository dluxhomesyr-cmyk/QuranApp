import '../domain/reciter_model.dart';

/// القراء الثمانية المدعومون. أسماء المجلدات من everyayah.com.
/// القراء ذوو الشارة «مصحف معلم» تسجيلاتهم تعليمية بترديد خلف المعلم.
class RecitersCatalog {
  RecitersCatalog._();

  static const List<ReciterModel> all = [
    ReciterModel(
      id: 'minshawi_teacher',
      nameAr: 'محمد صديق المنشاوي',
      nameEn: 'Mohamed Siddiq Al-Minshawi',
      everyAyahFolder: 'Minshawy_Teacher_128kbps',
      isTeacherMushaf: true,
      note: 'ترديد الأطفال خلف المعلم',
    ),
    ReciterModel(
      id: 'husary_teacher',
      nameAr: 'محمود خليل الحصري',
      nameEn: 'Mahmoud Khalil Al-Husary',
      everyAyahFolder: 'Husary_Muallim_128kbps',
      isTeacherMushaf: true,
      note: 'تلاوة المعلم للتعليم',
    ),
    ReciterModel(
      id: 'alafasy',
      nameAr: 'مشاري راشد العفاسي',
      nameEn: 'Mishari Rashid Al-Afasy',
      everyAyahFolder: 'Alafasy_128kbps',
    ),
    ReciterModel(
      id: 'tunaiji_teacher',
      nameAr: 'خليفة الطنيجي',
      nameEn: 'Khalifa Al-Tunaiji',
      everyAyahFolder: 'Khalefa_Al_Tunaiji_64kbps',
      isTeacherMushaf: true,
      note: 'مصحف المعلم',
    ),
    ReciterModel(
      id: 'ghamdi',
      nameAr: 'سعد الغامدي',
      nameEn: 'Saad Al-Ghamdi',
      everyAyahFolder: 'Ghamadi_40kbps',
    ),
    ReciterModel(
      id: 'muaiqly',
      nameAr: 'ماهر المعيقلي',
      nameEn: 'Maher Al-Muaiqly',
      everyAyahFolder: 'MaherAlMuaiqly128kbps',
    ),
    ReciterModel(
      id: 'abdulbasit',
      nameAr: 'عبد الباسط عبد الصمد',
      nameEn: 'Abdul Basit Abdul Samad',
      everyAyahFolder: 'Abdul_Basit_Murattal_192kbps',
    ),
    ReciterModel(
      id: 'dossary',
      nameAr: 'ياسر الدوسري',
      nameEn: 'Yasser Al-Dosari',
      everyAyahFolder: 'Yasser_Ad-Dussary_128kbps',
    ),
  ];

  /// القارئ الافتراضي: مصحف المعلم للمنشاوي (مناسب للأطفال).
  static ReciterModel get defaultReciter => all.first;

  static ReciterModel byId(String? id) =>
      all.firstWhere((r) => r.id == id, orElse: () => all.first);
}
