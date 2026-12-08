import 'package:flutter/material.dart';

class LivingTreeScreen extends StatelessWidget {
  const LivingTreeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('شجرة القرآن الحية')),
      body: const Center(
        child: Text('قريباً: شجرتك تكبر مع كل آية تحفظها'),
      ),
    );
  }
}
