import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  late stt.SpeechToText _speech;
  bool _isInitialized = false;

  Future<bool> initialize() async {
    if (_isInitialized) return true;

    // Solicitar permiso de micrófono
    var status = await Permission.microphone.request();
    if (!status.isGranted) {
      return false;
    }

    _speech = stt.SpeechToText();
    _isInitialized = await _speech.initialize(
      onError: (error) => print('Error de reconocimiento: $error'),
      onStatus: (status) => print('Estado: $status'),
    );

    return _isInitialized;
  }

  Future<String> listen({String localeId = 'es_ES'}) async {
    if (!_isInitialized) {
      bool initialized = await initialize();
      if (!initialized) return '';
    }

    String recognizedText = '';

    await _speech.listen(
      onResult: (result) {
        recognizedText = result.recognizedWords;
      },
      localeId: localeId,
      listenFor: Duration(seconds: 30),
      pauseFor: Duration(seconds: 3),
      partialResults: false,
      cancelOnError: true,
    );

    // Esperar a que termine de escuchar
    await Future.delayed(Duration(seconds: 5));
    await _speech.stop();

    return recognizedText;
  }

  Future<void> stop() async {
    if (_isInitialized) {
      await _speech.stop();
    }
  }

  bool get isListening => _speech.isListening;
  bool get isAvailable => _isInitialized;
  
  // Obtener idiomas disponibles (nueva característica en 7.0.0)
  Future<List<stt.LocaleName>> getLocales() async {
    if (!_isInitialized) {
      await initialize();
    }
    return _speech.locales();
  }
}