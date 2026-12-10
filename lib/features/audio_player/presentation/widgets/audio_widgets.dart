import 'package:flutter/material.dart';

import '../../../../core/quran/quran_meta.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/reciters_catalog.dart';
import '../../domain/reciter_model.dart';

/// بطاقة اختيار (قارئ / سورة) تفتح نافذة اختيار عند الضغط.
class SelectorCard extends StatelessWidget {
  const SelectorCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primary.withAlpha(30),
                child: Icon(icon, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.lightInk)),
                    const SizedBox(height: 2),
                    Text(value,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink)),
                  ],
                ),
              ),
              if (badge != null)
                Container(
                  margin: const EdgeInsetsDirectional.only(end: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.sunGold,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(badge!,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink)),
                ),
              const Icon(Icons.expand_more_rounded, color: AppColors.lightInk),
            ],
          ),
        ),
      ),
    );
  }
}

/// عدّاد رقمي صغير (+ / -).
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.lightInk)),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: value > min ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove_circle_outline_rounded),
            ),
            SizedBox(
              width: 44,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink),
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

/// نافذة اختيار القارئ مع بحث.
Future<ReciterModel?> showReciterSheet(
  BuildContext context, {
  required ReciterModel selected,
}) {
  return showModalBottomSheet<ReciterModel>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _ReciterSheet(selected: selected),
  );
}

class _ReciterSheet extends StatefulWidget {
  const _ReciterSheet({required this.selected});

  final ReciterModel selected;

  @override
  State<_ReciterSheet> createState() => _ReciterSheetState();
}

class _ReciterSheetState extends State<_ReciterSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final list = RecitersCatalog.all.where((r) {
      if (q.isEmpty) return true;
      return r.nameAr.contains(_query.trim()) ||
          r.nameEn.toLowerCase().contains(q);
    }).toList();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'ابحث عن قارئ...',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16))),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final r = list[i];
                final selected = r == widget.selected;
                return ListTile(
                  title: Text(r.nameAr),
                  subtitle: r.note == null ? null : Text(r.note!),
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: AppColors.primary,
                  ),
                  trailing: r.isTeacherMushaf
                      ? const Chip(
                          label: Text('مصحف معلم',
                              style: TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                        )
                      : null,
                  onTap: () => Navigator.of(context).pop(r),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// نافذة اختيار السورة مع بحث بالاسم أو الرقم.
Future<int?> showSurahSheet(BuildContext context, {required int selected}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _SurahSheet(selected: selected),
  );
}

class _SurahSheet extends StatefulWidget {
  const _SurahSheet({required this.selected});

  final int selected;

  @override
  State<_SurahSheet> createState() => _SurahSheetState();
}

class _SurahSheetState extends State<_SurahSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim();
    final list = QuranMeta.surahs.where((s) {
      if (q.isEmpty) return true;
      return s.name.contains(q) || s.number.toString() == q;
    }).toList();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'ابحث باسم السورة أو رقمها...',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16))),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final s = list[i];
                return ListTile(
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: s.number == widget.selected
                        ? AppColors.primary
                        : AppColors.primary.withAlpha(25),
                    child: Text(
                      '${s.number}',
                      style: TextStyle(
                        fontSize: 12,
                        color: s.number == widget.selected
                            ? Colors.white
                            : AppColors.primary,
                      ),
                    ),
                  ),
                  title: Text(s.name),
                  subtitle: Text('${s.ayahCount} آية'),
                  onTap: () => Navigator.of(context).pop(s.number),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
