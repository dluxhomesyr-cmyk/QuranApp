import '../domain/reciter_model.dart';

/// دليل شامل لأكثر من 30 قارئاً مشهوراً ومصحف معلم (عبر EveryAyah و Quran.com CDN).
class RecitersCatalog {
  RecitersCatalog._();

  static const List<ReciterModel> all = [
    // مصاحف المعلم (للأطفال والتحفيظ)
    ReciterModel(
      id: 'minshawi_teacher',
      nameAr: 'محمد صديق المنشاوي (مصحف المعلم)',
      nameEn: 'Mohamed Siddiq Al-Minshawi (Teacher)',
      everyAyahFolder: 'Minshawy_Teacher_128kbps',
      isTeacherMushaf: true,
      note: 'ترديد الأطفال خلف المعلم',
    ),
    ReciterModel(
      id: 'husary_teacher',
      nameAr: 'محمود خليل الحصري (مصحف المعلم)',
      nameEn: 'Mahmoud Khalil Al-Husary (Teacher)',
      everyAyahFolder: 'Husary_Muallim_128kbps',
      isTeacherMushaf: true,
      note: 'تلاوة المعلم للتعليم الدقيق',
    ),
    ReciterModel(
      id: 'tunaiji_teacher',
      nameAr: 'خليفة الطنيجي (مصحف المعلم)',
      nameEn: 'Khalifa Al-Tunaiji (Teacher)',
      everyAyahFolder: 'Khalefa_Al_Tunaiji_64kbps',
      isTeacherMushaf: true,
      note: 'أداء هادئ وممتاز للأطفال',
    ),
    ReciterModel(
      id: 'hussary_children',
      nameAr: 'محمود خليل الحصري (مع ترديد الأطفال)',
      nameEn: 'Husary with Children',
      everyAyahFolder: 'Husary_with_Children_128kbps',
      isTeacherMushaf: true,
      note: 'ممتاز لحفظ الجزء والأجزاء الأخيرة',
    ),

    // مشاهير القراء والمرتلين
    ReciterModel(
      id: 'alafasy',
      nameAr: 'مشاري راشد العفاسي',
      nameEn: 'Mishari Rashid Al-Afasy',
      everyAyahFolder: 'Alafasy_128kbps',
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
      nameAr: 'عبد الباسط عبد الصمد (مرتل)',
      nameEn: 'Abdul Basit Murattal',
      everyAyahFolder: 'Abdul_Basit_Murattal_192kbps',
    ),
    ReciterModel(
      id: 'abdulbasit_mujawwad',
      nameAr: 'عبد الباسط عبد الصمد (مجود)',
      nameEn: 'Abdul Basit Mujawwad',
      everyAyahFolder: 'Abdul_Basit_Mujawwad_128kbps',
    ),
    ReciterModel(
      id: 'dossary',
      nameAr: 'ياسر الدوسري',
      nameEn: 'Yasser Al-Dosari',
      everyAyahFolder: 'Yasser_Ad-Dussary_128kbps',
    ),
    ReciterModel(
      id: 'sudais',
      nameAr: 'عبد الرحمن السديس',
      nameEn: 'Abdul Rahman Al-Sudais',
      everyAyahFolder: 'Abdurrahmaan_As-Sudais_192kbps',
    ),
    ReciterModel(
      id: 'shuraim',
      nameAr: 'سعود الشريم',
      nameEn: 'Saud Al-Shuraim',
      everyAyahFolder: 'Saood_ash-Shuraym_128kbps',
    ),
    ReciterModel(
      id: 'ajamy',
      nameAr: 'أحمد بن علي العجمي',
      nameEn: 'Ahmed Al-Ajamy',
      everyAyahFolder: 'Ahmed_ibn_Ali_al-Ajamy_128kbps',
    ),
    ReciterModel(
      id: 'menshawi_murattal',
      nameAr: 'محمد صديق المنشاوي (مرتل)',
      nameEn: 'Mohamed Siddiq Al-Minshawi (Murattal)',
      everyAyahFolder: 'Minshawy_Murattal_128kbps',
    ),
    ReciterModel(
      id: 'husary_murattal',
      nameAr: 'محمود خليل الحصري (مرتل)',
      nameEn: 'Mahmoud Khalil Al-Husary (Murattal)',
      everyAyahFolder: 'Husary_128kbps',
    ),
    ReciterModel(
      id: 'ayyoub',
      nameAr: 'محمد أيوب',
      nameEn: 'Muhammad Ayyoub',
      everyAyahFolder: 'Muhammad_Ayyoub_128kbps',
    ),
    ReciterModel(
      id: 'jibreel',
      nameAr: 'محمد جبريل',
      nameEn: 'Muhammad Jibreel',
      everyAyahFolder: 'Muhammad_Jibreel_128kbps',
    ),
    ReciterModel(
      id: 'budair',
      nameAr: 'صلاح البدير',
      nameEn: 'Salah Al-Budair',
      everyAyahFolder: 'Salah_Al_Budair_128kbps',
    ),
    ReciterModel(
      id: 'hatem_farid',
      nameAr: 'حازم فريد الواعر',
      nameEn: 'Hatem Farid',
      everyAyahFolder: 'Hatim_Farid_AlWaer_128kbps',
    ),
    ReciterModel(
      id: 'hazza',
      nameAr: 'هزاع البلوشي',
      nameEn: 'Hazza Al-Bulushi',
      everyAyahFolder: 'Hazza_AlBalushi_128kbps',
    ),
    ReciterModel(
      id: 'ibrahim_walk',
      nameAr: 'إبراهيم ولك (ترجمة إنجليزية)',
      nameEn: 'Ibrahim Walk (English Translation)',
      everyAyahFolder: 'English/Ibrahim_Walk_128kbps',
      note: 'ترجمة معاني القرآن بالإنجليزية للأطفال',
    ),
    ReciterModel(
      id: 'shuraym',
      nameAr: 'عبد الله بصفر',
      nameEn: 'Abdullah Basfar',
      everyAyahFolder: 'Abdullah_Basfar_192kbps',
    ),
    ReciterModel(
      id: 'ibrahim_al_akhdar',
      nameAr: 'إبراهيم الأخضر',
      nameEn: 'Ibrahim Al-Akhdar',
      everyAyahFolder: 'Ibrahim_Al_Akhdar_64kbps',
    ),
    ReciterModel(
      id: 'fares_abad',
      nameAr: 'فارس عباد',
      nameEn: 'Fares Abbad',
      everyAyahFolder: 'Fares_Abbad_64kbps',
    ),
    ReciterModel(
      id: 'ali_jaber',
      nameAr: 'علي جابر',
      nameEn: 'Ali Jaber',
      everyAyahFolder: 'Ali_Jaber_64kbps',
    ),
    ReciterModel(
      id: 'muhammad_siddiq',
      nameAr: 'عبد المحسن القاسم',
      nameEn: 'Abdul Mohsin Al-Qasim',
      everyAyahFolder: 'Abdual_Muhsin_Al-Qasim_192kbps',
    ),
    ReciterModel(
      id: 'sahl_yasin',
      nameAr: 'سهل ياسين',
      nameEn: 'Sahl Yasin',
      everyAyahFolder: 'Sahl_Yasin_128kbps',
    ),
    ReciterModel(
      id: 'shatri',
      nameAr: 'أبو بكر الشاطري',
      nameEn: 'Abu Bakr Al-Shatri',
      everyAyahFolder: 'Abu_Bakr_Ash-Shatri_128kbps',
    ),
    ReciterModel(
      id: 'tablawi',
      nameAr: 'محمد محمود الطبلاوي',
      nameEn: 'Mohamed محمود Al-Tablawi',
      everyAyahFolder: 'Mohamed_Al_Tablawi_128kbps',
    ),
    ReciterModel(
      id: 'rifai',
      nameAr: 'هاني الرفاعي',
      nameEn: 'Hani Ar-Rifai',
      everyAyahFolder: 'Hani_Rifai_192kbps',
    ),
    ReciterModel(
      id: 'akram_al_alaqmi',
      nameAr: 'أكرم العلاقمي',
      nameEn: 'Akram Al-Alaqmi',
      everyAyahFolder: 'Akram_Al_Alaqmi_128kbps',
    ),
  ];

  static ReciterModel get defaultReciter => all.first;

  static ReciterModel byId(String? id) =>
      all.firstWhere((r) => r.id == id, orElse: () => all.first);
}
