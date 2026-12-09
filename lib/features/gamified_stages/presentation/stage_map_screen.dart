import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../../core/theme/app_theme.dart';

class StageMapScreen extends StatefulWidget {
  const StageMapScreen({super.key});

  @override
  State<StageMapScreen> createState() => _StageMapScreenState();
}

class _StageMapScreenState extends State<StageMapScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isListening = false;
  int _currentStage = 1;
  double _accuracy = 0.0;

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _startVoiceStage() async {
    // 1. Play Audio Prompt (Teacher recites first part)
    setState(() => _isListening = false);
    try {
      // Mocking audio prompt for the stage
      await _audioPlayer.setUrl('https://everyayah.com/data/Husary_Muallim_128kbps/001001.mp3');
      await _audioPlayer.play();
    } catch (e) {
      debugPrint('Audio error: $e');
    }

    // 2. Wait for completion, then start listening
    _audioPlayer.playerStateStream.listen((state) async {
      if (state.processingState == ProcessingState.completed && mounted && !_isListening) {
        setState(() => _isListening = true);
        // Simulate voice recognition delay
        await Future.delayed(const Duration(seconds: 3));
        if (mounted) _evaluateRecitation(true);
      }
    });
  }

  void _evaluateRecitation(bool isCorrect) {
    setState(() => _isListening = false);
    if (isCorrect) {
      _accuracy = 100.0;
      _playFeedbackSound(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أحسنت! تلاوة صحيحة ومباركة 🌟')),
      );
      if (_currentStage < 30) setState(() => _currentStage++);
    } else {
      _accuracy = 40.0;
      _playFeedbackSound(false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حاول مرة أخرى بتركيز، أنت بطل! ❤️')),
      );
    }
  }

  Future<void> _playFeedbackSound(bool success) async {
    // In a real app, play local assets: 'assets/audio/correct.mp3' or 'assets/audio/wrong.mp3'
    debugPrint(success ? 'Playing cheerful success sound' : 'Playing gentle sad sound');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('خريطة المراحل الصوتية الذكية')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE0F7FA), Colors.white],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Text(
              'المرحلة الحالية: $_currentStage',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 10),
            const Text('استمع للشيخ ثم أكمل الآية بصوتك', style: TextStyle(fontSize: 16)),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: _isListening ? Colors.red.withOpacity(0.1) : AppColors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _isListening ? Colors.red : AppColors.primary,
                          width: 4,
                        ),
                      ),
                      child: Icon(
                        _isListening ? Icons.mic_rounded : Icons.play_circle_fill_rounded,
                        size: 100,
                        color: _isListening ? Colors.red : AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _isListening ? 'جاري الاستماع لتلاوتك...' : 'جاهز للمرحلة القادمة',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _isListening ? Colors.red : AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(32),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: _isListening ? null : _startVoiceStage,
                  icon: const Icon(Icons.record_voice_over_rounded),
                  label: const Text('بدء التحدي الصوتي للمرحلة', style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
