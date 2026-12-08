import 'package:flutter/material.dart';

class StageMapScreen extends StatelessWidget {
  const StageMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('خريطة المراحل')),
      body: const Center(
        child: Text('قريباً: خريطة المراحل والنجوم'),
      ),
    );
  }
}
