import 'package:flutter/material.dart';
import '../services/speech_service.dart';
import '../services/tts_service.dart';

class VoiceTextField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final String hint;
  final IconData icon;

  const VoiceTextField({
    Key? key,
    required this.label,
    required this.controller,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.hint = '',
    this.icon = Icons.person,
  }) : super(key: key);

  @override
  _VoiceTextFieldState createState() => _VoiceTextFieldState();
}

class _VoiceTextFieldState extends State<VoiceTextField> {
  final SpeechService _speechService = SpeechService();
  final TTSService _tts = TTSService();
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _speechService.initialize();
    _tts.initialize();
  }

  Future<void> _listen() async {
    if (_isListening) return;

    setState(() => _isListening = true);

    // Anunciar qué campo se está dictando
    await _tts.speak('Dictando ${widget.label}. Habla ahora.');

    // Esperar a que termine de hablar
    await Future.delayed(Duration(seconds: 2));

    // Escuchar
    final texto = await _speechService.listen();

    if (texto.isNotEmpty) {
      widget.controller.text = texto;
      await _tts.speak('Escrito: $texto');
    } else {
      await _tts.speak('No escuché nada. Intenta de nuevo.');
    }

    setState(() => _isListening = false);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${widget.label}. Toca el micrófono para dictar.',
      child: TextField(
        controller: widget.controller,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        style: TextStyle(fontSize: 18, color: Colors.white),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          prefixIcon: Icon(widget.icon, color: Color(0xFF6366F1), size: 28),
          suffixIcon: IconButton(
            icon: Icon(
              _isListening ? Icons.mic : Icons.mic_none,
              color: _isListening ? Colors.red : Colors.green,
              size: 32,
            ),
            onPressed: _listen,
            tooltip: 'Dictar ${widget.label}',
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _speechService.stop();
    super.dispose();
  }
}