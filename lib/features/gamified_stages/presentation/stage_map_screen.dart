import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class StageMapScreen extends StatelessWidget {
  const StageMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('خريطة المراحل (30 جزءاً والنجوم)'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE1F5FE), AppColors.background],
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 30,
          itemBuilder: (context, index) {
            final stageNo = 30 - index; // يبدأ من جزء عمّ (30) إلى البقرة (1)
            final isUnlocked = stageNo >= 25; // الأجزاء الأخيرة مفتوحة للبدء
            final stars = isUnlocked ? (stageNo % 3) + 1 : 0;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: isUnlocked ? 3 : 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              color: isUnlocked ? Colors.white : Colors.grey.shade100,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: CircleAvatar(
                  radius: 26,
                  backgroundColor: isUnlocked ? AppColors.sun : Colors.grey.shade400,
                  child: Text(
                    '$stageNo',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                  ),
                ),
                title: Text(
                  'المرحلة $stageNo: الجزء $stageNo',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isUnlocked ? AppColors.ink : Colors.grey,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      for (var s = 0; s < 3; s++)
                        Icon(
                          s < stars ? Icons.star_rounded : Icons.star_border_rounded,
                          color: AppColors.sun,
                          size: 20,
                        ),
                      const SizedBox(width: 8),
                      Text(
                        isUnlocked ? 'مكتمل ومفتوح' : 'مغلق (أكمل المرحلة السابقة)',
                        style: TextStyle(fontSize: 12, color: isUnlocked ? AppColors.leaf : Colors.grey),
                      ),
                    ],
                  ),
                ),
                trailing: IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: isUnlocked ? AppColors.primary : Colors.grey.shade300,
                  ),
                  icon: Icon(isUnlocked ? Icons.play_arrow_rounded : Icons.lock_rounded, color: Colors.white),
                  onPressed: isUnlocked
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('تم فتح مرحلة الجزء $stageNo بنجاح. ابدأ الحفظ والتلاوة!')),
                          );
                        }
                      : null,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
