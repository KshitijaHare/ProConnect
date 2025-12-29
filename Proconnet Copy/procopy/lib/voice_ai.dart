// lib/voice_ai.dart
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart' as stt;
import 'package:speech_to_text/speech_to_text.dart' as stt;

typedef SpeechResultCallback = void Function(String recognizedText);

class VoiceAI {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _speechAvailable = false;
  bool _isListening = false;

  Future<void> init() async {
    // TTS setup: language and pitch can be changed
    try {
      await _tts.setLanguage("en-IN"); // change to en-US if you prefer
      await _tts.setPitch(1.0);
    } catch (e) {
      // ignore tts init errors for now
    }

    // Initialize speech-to-text (STT). On web this will check browser support.
    try {
      _speechAvailable = await _speech.initialize(
        onError: (err) {
          // handle error if you want
          // print('STT init error: $err');
        },
        onStatus: (status) {
          // status values: listening, notListening, done...
          // print('STT status: $status');
        },
      );
    } catch (e) {
      _speechAvailable = false;
    }
  }

  Future<void> speak(String text, {bool awaitCompletion = false}) async {
    if (text.trim().isEmpty) return;
    if (_isListening) stopListening();
    if (awaitCompletion) {
      await _tts.awaitSpeakCompletion(true);
    }
    await _tts.speak(text);
  }

  Future<void> startListening(SpeechResultCallback onResult,
      {int listenForSeconds = 6,
      String localeId = 'en_IN'}) async {
    if (!_speechAvailable) {
      // try to initialize again
      _speechAvailable = await _speech.initialize();
    }
    if (!_speechAvailable) {
      onResult("Speech recognition not available.");
      return;
    }
    if (_isListening) return;

    _isListening = true;
    _speech.listen(
      onResult: (stt.SpeechRecognitionResult result) {
        // result.recognizedWords has the best guess so far
        if (result.finalResult) {
          onResult(result.recognizedWords);
          stopListening(); // stop after final capture
        } else {
          // Optional: you can send intermediate/transient results:
          // onResult(result.recognizedWords);
        }
      },
      listenFor: Duration(seconds: listenForSeconds),
      pauseFor: Duration(seconds: 2),
      partialResults: true,
      localeId: localeId.replaceAll('-', '_'), // speech_to_text expects underscore
    );
  }

  void stopListening() {
    if (!_isListening) return;
    _speech.stop();
    _isListening = false;
  }

  void dispose() {
    _tts.stop();
    stopListening();
  }
}
