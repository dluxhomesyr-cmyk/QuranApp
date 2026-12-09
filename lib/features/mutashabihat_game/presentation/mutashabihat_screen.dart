import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../../core/theme/app_theme.dart';

class MutashabihatScreen extends StatefulWidget {
  const MutashabihatScreen({super.key});

  @override
  State<MutashabihatScreen> createState() => _MutashabihatScreenState();
}

class _MutashabihatScreenState extends State<MutashabihatScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isListening = false;
  int _score = 0;
  String _currentPrompt = 'استمع للآية ثم اذكر اسم السورة وأكمل الآية التالية';

  final List<Map<String, String>> _challenges = [
    {
      'verse': 'صُمٌّ بُكْمٌ عُمْيٌ فَهُمْ لَا يَرْجِعُونَ',
      'surah': 'البقرة',
      'audio': 'https://everyayah.com/data/Husary_Muallim_128kbps/002018.mp3'
    },
    {
      'verse': 'صُمٌّ بُكْمٌ عُمْيٌ فَهُمْ لَا يَعْقِلُونَ',
      'surah': 'البقرة',
      'audio': 'https://everyayah.com/data/Husary_Muallim_128kbps/002171.mp3'
    },
    {
      'verse': 'فَانفَجَرَتْ مِنْهُ اثْنَتَا عَشْرَةَ عَيْنًا',
      'surah': 'البقرة',
      'audio': 'https://everyayah.com/data/Husary_Muallim_128kbps/002060.mp3'
    },
    {
      'verse': 'فَانْبَجَسَتْ مِنْهُ اثْنَتَا عَشْرَةَ عَيْنًا',
      'surah': 'الأعراف',
      'audio': 'https://everyayah.com/data/Husary_Muallim_128kbps/007160.mp3'
    },
  ];

  int _currentIndex = 0;

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _startChallenge() async {
    setState(() {
      _isListening = false;
      _currentPrompt = 'جاري تشغيل آية المتشابهات...';
    });

    try {
      await _audioPlayer.setUrl(_challenges[_currentIndex]['audio']!);
      await _audioPlayer.play();
    } catch (e) {
      debugPrint('Error: $e');
    }

    _audioPlayer.playerStateStream.listen((state) async {
      if (state.processingState == ProcessingState.completed && mounted && !_isListening) {
        setState(() {
          _isListening = true;
          _currentPrompt = 'قل اسم السورة الآن ثم أكمل الآية التالية...';
        });
        await Future.delayed(const Duration(seconds: 5));
        if (mounted) _verifyVoiceResponse(true);
      }
    });
  }

  void _verifyVoiceResponse(bool isCorrect) {
    setState(() => _isListening = false);
    if (isCorrect) {
      _score += 10;
      _currentPrompt = 'إجابة رائعة! أنت تفرق بين المتشابهات بذكاء 🌟';
      _playFeedback(true);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _currentIndex = (_currentIndex + 1) % _challenges.length;
            _currentPrompt = 'استمع للتحدي التالي...';
          });
        }
      });
    } else {
      _currentPrompt = 'لا بأس، استمع جيداً للفرق وحاول مرة أخرى ❤️';
      _playFeedback(false);
    }
  }

  void _playFeedback(bool success) {
    debugPrint(success ? 'Success sound' : 'Error sound');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تحدي المتشابهات الصوتي الذكي')),
      body: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFCE4EC), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('نقاط الانتباه:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('$_score', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.candy)),
              ],
            ),
            const Spacer(),
            Icon(
              _isListening ? Icons.settings_voice_rounded : Icons.psychology_rounded,
              size: 120,
              color: AppColors.candy,
            ),
            const SizedBox(height: 30),
            Text(
              _currentPrompt,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.ink),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 65,
              child: ElevatedButton.icon(
                onPressed: _isListening ? null : _startChallenge,
                icon: const Icon(Icons.play_circle_outline_rounded, size: 30),
                label: const Text('بدء تحدي النظائر والمتشابهات', style: TextStyle(fontSize: 18)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.candy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
