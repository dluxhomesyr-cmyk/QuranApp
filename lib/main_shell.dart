import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/mushaf_viewer/presentation/mushaf_screen.dart';
import 'features/gamified_stages/presentation/stage_map_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _tabs = [
    const MushafScreen(),
    const StageMapScreen(),
    const _SettingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.softGold.withOpacity(0.3),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_rounded, color: AppColors.emeraldGreen),
            selectedIcon: Icon(Icons.menu_book_rounded, color: AppColors.emeraldGreen),
            label: 'المصحف',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_activity_rounded, color: AppColors.emeraldGreen),
            selectedIcon: Icon(Icons.local_activity_rounded, color: AppColors.emeraldGreen),
            label: 'النشاط',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_rounded, color: AppColors.emeraldGreen),
            selectedIcon: Icon(Icons.settings_rounded, color: AppColors.emeraldGreen),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات - غَرْسُ الهُدَى'),
        backgroundColor: AppColors.emeraldGreen,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_rounded, color: AppColors.emeraldGreen),
              title: const Text('حساب الطفل'),
              subtitle: const Text('إدارة الملف الشخصي والمستوى'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.volume_up_rounded, color: AppColors.emeraldGreen),
              title: const Text('إعدادات الصوت والقراء'),
              subtitle: const Text('تحميل السور والتحكم بالتلاوة'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.palette_rounded, color: AppColors.emeraldGreen),
              title: const Text('المظهر والخطوط'),
              subtitle: const Text('تخصيص حجم الخط وألوان المصحف'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded, color: AppColors.emeraldGreen),
              title: const Text('عن تطبيق غَرْسُ الهُدَى'),
              subtitle: const Text('الإصدار 0.2.0 - مجاني بالكامل'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }
}
