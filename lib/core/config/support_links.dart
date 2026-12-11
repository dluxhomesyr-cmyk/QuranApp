import 'package:flutter/material.dart';

/// رابط حساب يُعرض للمستخدم لدعم المطوّر وتقدير جهوده.
class SupportLink {
  const SupportLink({
    required this.title,
    required this.subtitle,
    required this.url,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String url;
  final IconData icon;
}

/// false: يظهر زر "تخطّي" ليدخل الزائر بمرونة، مع تشجيعه على الدعم الطوعي.
const bool kSupportGateRequired = false;

/// قائمة روابط المطوّر التي تظهر في شاشة الدعم.
const List<SupportLink> kSupportLinks = <SupportLink>[
  SupportLink(
    title: 'قناتنا على يوتيوب',
    subtitle: 'اشتراكك دعمٌ لاستمرار هذا التطبيق مجاناً للجميع',
    url: 'https://youtube.com/@dluxhomesyr',
    icon: Icons.play_circle_fill_rounded,
  ),
  SupportLink(
    title: 'حسابنا على تيك توك',
    subtitle: 'نقدّر متابعتك وتشجيعك لجهود فريق التطوير',
    url: 'https://www.tiktok.com/@.dlux.home3',
    icon: Icons.music_note_rounded,
  ),
  SupportLink(
    title: 'صفحتنا على إنستغرام',
    subtitle: 'تابعنا كهدية تقدير لجهودنا في خدمة القرآن الكريم',
    url: 'https://www.instagram.com/mfrwshtbwwtn',
    icon: Icons.camera_alt_rounded,
  ),
  SupportLink(
    title: 'التواصل مع المطوّر (تيليجرام)',
    subtitle: 'حساب شخصي لاستقبال اقتراحاتكم وملاحظاتكم',
    url: 'https://t.me/MyDLuxHome',
    icon: Icons.send_rounded,
  ),
];
