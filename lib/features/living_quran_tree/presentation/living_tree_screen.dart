import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class LivingTreeScreen extends StatefulWidget {
  const LivingTreeScreen({super.key});

  @override
  State<LivingTreeScreen> createState() => _LivingTreeScreenState();
}

class _LivingTreeScreenState extends State<LivingTreeScreen> {
  int _treeLevel = 3;
  int _waterPoints = 140;
  int _fruitsCount = 5;
  double _health = 1.0;

  void _waterTree() {
    setState(() {
      _waterPoints += 20;
      if (_waterPoints >= 200) {
        _treeLevel++;
        _fruitsCount += 2;
        _waterPoints = 0;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('رويَت شجرة القرآن بنجاح! لقد نمت وأثمرت ثماراً مباركة.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('شجرة القرآن الحية (تكبر بالحفظ والتلاوة)'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE8F5E9), AppColors.background],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // معلومات الشجرة
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _InfoBadge(title: 'المستوى', value: '$_treeLevel', icon: Icons.park_rounded, color: AppColors.leaf),
                  _InfoBadge(title: 'نقاط الماء', value: '$_waterPoints/200', icon: Icons.water_drop_rounded, color: AppColors.sky),
                  _InfoBadge(title: 'الثمار', value: '$_fruitsCount', icon: Icons.eco_rounded, color: AppColors.sun),
                ],
              ),
              const Spacer(),
              // رسم الشجرة الحية التفاعلية
              Container(
                height: 280,
                width: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.leaf.withOpacity(0.15),
                  border: Border.all(color: AppColors.leaf, width: 3),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.park_rounded, size: 120, color: AppColors.leaf),
                    const SizedBox(height: 12),
                    Text(
                      'شجرة القرآن - مستوى $_treeLevel',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.ink),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '«كلما قرأت وحفظت، ازدهرت شجرتك ونمت»',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // زر سقي الشجرة
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.leaf,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  icon: const Icon(Icons.water_drop_rounded, size: 26),
                  label: const Text('اسقِ الشجرة الآن (أكملت ورد اليوم)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  onPressed: _waterTree,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.title, required this.value, required this.icon, required this.color});

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
        ],
      ),
    );
  }
}
