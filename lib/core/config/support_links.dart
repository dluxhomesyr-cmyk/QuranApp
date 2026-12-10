import 'package:flutter/material.dart';

/// رابط حساب يُطلب من المستخدم دعمه قبل دخول التطبيق.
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

/// true: لا يدخل المستخدم التطبيق قبل فتح كل الروابط.
/// false: يظهر زر "تخطّي".
const bool kSupportGateRequired = true;

/// ضع هنا روابط حساباتك الحقيقية (يوتيوب، إنستغرام، تيك توك، تيليجرام...).
/// إذا تركت القائمة فارغة فلن تظهر شاشة الدعم أصلاً.
///
/// مثال (احذف علامات التعليق وبدّل الرابط):
/// SupportLink(
///   title: 'قناتنا على يوتيوب',
///   subtitle: 'اشترك وفعّل التنبيهات',
///   url: 'https://www.youtube.com/@your_channel',
///   icon: Icons.play_circle_fill_rounded,
/// ),
const List<SupportLink> kSupportLinks = <SupportLink>[];
