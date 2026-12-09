import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class MutashabihatScreen extends StatefulWidget {
  const MutashabihatScreen({super.key});

  @override
  State<MutashabihatScreen> createState() => _MutashabihatScreenState();
}

class _MutashabihatScreenState extends State<MutashabihatScreen> {
  int _score = 0;
  int _currentIndex = 0;

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'أي الآيات التالية وردت في سورة البقرة وليست في آل عمران؟',
      'options': [
        'وإذ أخذنا ميثاق بني إسرائيل لا تعبدون إلا الله',
        'وما محمد إلا رسول قد خلت من قبله الرسل',
        'إن الدين عند الله الإسلام',
      ],
      'correct': 0,
    },
    {
      'question': 'اختر الخيار الصحيح في خواتيم الآيات:',
      'options': [
        'وكان الله عليماً حكيماً',
        'والله بصير بما تعملون',
        'إن الله غفور رحيم',
      ],
      'correct': 0,
    },
  ];

  void _answer(int selectedIdx) {
    final q = _questions[_currentIndex];
    final isCorrect = selectedIdx == q['correct'];

    if (isCorrect) {
      setState(() => _score += 10);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('إجابة صحيحة! أحسنت التميز بين الآيات المتشابهة.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('إجابة خاطئة. حاول مرة أخرى وتدبر الآية الكريمة.')),
      );
    }

    setState(() {
      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
      } else {
        _currentIndex = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('لعبة المتشابهات (تمييز الآيات المتشابهة)'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFCE4EC), AppColors.background],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('السؤال ${_currentIndex + 1} من ${_questions.length}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Chip(
                    backgroundColor: AppColors.candy.withOpacity(0.2),
                    label: Text('النقاط: $_score', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.candy)),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    q['question'],
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.ink, height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              for (var i = 0; i < (q['options'] as List).length; i++)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.ink,
                      elevation: 2,
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
                      ),
                    ),
                    onPressed: () => _answer(i),
                    child: Text(
                      q['options'][i],
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
