import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class LivingTreeScreen extends StatefulWidget {
  const LivingTreeScreen({super.key});

  @override
  State<LivingTreeScreen> createState() => _LivingTreeScreenState();
}

class _LivingTreeScreenState extends State<LivingTreeScreen> {
  int _treeStage = 0; // 0: جافة ومجدبة | 1: براعم وأوراق خضراء | 2: أزهار متفتحة | 3: مثمرة بالسور المحفوظة
  int _waterDrops = 0;
  final List<String> _completedSurahs = ['الفاتحة', 'الملك', 'يس', 'الواقعة', 'الرحمن', 'النبأ'];

  void _waterTree() {
    setState(() {
      _waterDrops += 25;
      if (_waterDrops >= 100 && _treeStage < 3) {
        _treeStage++;
        _waterDrops = 0;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_treeStage == 0
            ? 'سُقيت الشجرة! بدأت تظهر بعض البراعم الخضراء.'
            : _treeStage == 1
                ? 'رائع! تفتحت الأزهار الجميلة على أغصان الشجرة.'
                : 'تبارك الله! أثمرت الشجرة سور القرآن الكريم المباركة.'),
      ),
    );
  }

  void _resetTree() {
    setState(() {
      _treeStage = 0;
      _waterDrops = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    String stageTitle = '';
    Color treeColor = Colors.brown;
    IconData treeIcon = Icons.dry_rounded;

    if (_treeStage == 0) {
      stageTitle = 'شجرة جافة وبحاجة للرعاية والحفظ';
      treeColor = Colors.brown.shade400;
      treeIcon = Icons.dry_rounded;
    } else if (_treeStage == 1) {
      stageTitle = 'تبدأ بالازخضار وبصق أوراق جديدة';
      treeColor = Colors.lightGreen;
      treeIcon = Icons.spa_rounded;
    } else if (_treeStage == 2) {
      stageTitle = 'أزهار متفتحة وعبق قرآني مبارك';
      treeColor = AppColors.primary;
      treeIcon = Icons.local_florist_rounded;
    } else {
      stageTitle = 'شجرة مثمرة يانعة بالسور المحفوظة';
      treeColor = Colors.green.shade800;
      treeIcon = Icons.park_rounded;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('شجرة القرآن الحية (من الجفاف إلى الإثمار)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'إعادة ضبط الشجرة',
            onPressed: _resetTree,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _treeStage == 0 ? Colors.brown.shade50 : const Color(0xFFE8F5E9),
              AppColors.background,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _Badge(title: 'المرحلة', value: '$_treeStage / 3', icon: Icons.trending_up_rounded, color: AppColors.primary),
                  _Badge(title: 'الري والحفظ', value: '$_waterDrops%', icon: Icons.water_drop_rounded, color: AppColors.sky),
                  _Badge(title: 'الثمار', value: '${_treeStage == 3 ? _completedSurahs.length : 0}', icon: Icons.eco_rounded, color: Colors.amber.shade700),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Center(
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: treeColor.withOpacity(0.15),
                      border: Border.all(color: treeColor, width: 3),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(treeIcon, size: 100, color: treeColor),
                        const SizedBox(height: 12),
                        Text(
                          stageTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: treeColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_treeStage == 3) ...[
                const Text(
                  'ثمار السور المحفوظة على الأغصان:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: _completedSurahs
                      .map((s) => Chip(
                            backgroundColor: Colors.amber.shade700.withOpacity(0.3),
                            avatar: const Icon(Icons.eco_rounded, size: 16, color: Colors.amber.shade700),
                            label: Text('سورة $s', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  icon: const Icon(Icons.water_drop_rounded, size: 24),
                  label: Text(
                    _treeStage < 3 ? 'اسقِ الشجرة بحفظ آية جديدة' : 'الشجرة ممتلئة بالثمار المباركة!',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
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

class _Badge extends StatelessWidget {
  const _Badge({required this.title, required this.value, required this.icon, required this.color});

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 2),
          Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color)),
        ],
      ),
    );
  }
}
