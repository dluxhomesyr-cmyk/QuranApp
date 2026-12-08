import 'package:flutter/material.dart';

class MutashabihatScreen extends StatelessWidget {
  const MutashabihatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لعبة المتشابهات')),
      body: const Center(
        child: Text('قريباً: فرّق بين الآيات المتشابهة'),
      ),
    );
  }
}
