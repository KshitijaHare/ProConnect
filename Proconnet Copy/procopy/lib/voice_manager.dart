import 'package:flutter_tts/flutter_tts.dart';

class VoiceManager {
  // Singleton pattern
  VoiceManager._internal();
  static final VoiceManager _instance = VoiceManager._internal();
  factory VoiceManager() => _instance;

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    await _tts.setLanguage("en-US"); // or en-IN
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.4);
    _initialized = true;
  }

  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    if (!_initialized) await init();

    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
