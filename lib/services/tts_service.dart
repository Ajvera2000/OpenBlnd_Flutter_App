import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final TTSService _instance = TTSService._internal();
  factory TTSService() => _instance;
  TTSService._internal();

  late FlutterTts _flutterTts;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    _flutterTts = FlutterTts();

    await _flutterTts.setLanguage('es-ES');
    await _flutterTts.setSpeechRate(0.5); // Velocidad (0.5 = lento, 1.0 = normal)
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    _isInitialized = true;
  }

  Future<void> speak(String text) async {
    if (!_isInitialized) {
      await initialize();
    }

    // Detener cualquier audio anterior
    await stop();

    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    if (_isInitialized) {
      await _flutterTts.stop();
    }
  }

  Future<void> pause() async {
    if (_isInitialized) {
      await _flutterTts.pause();
    }
  }

  Future<void> setRate(double rate) async {
    if (_isInitialized) {
      await _flutterTts.setSpeechRate(rate);
    }
  }

  Future<void> setVolume(double volume) async {
    if (_isInitialized) {
      await _flutterTts.setVolume(volume);
    }
  }
}