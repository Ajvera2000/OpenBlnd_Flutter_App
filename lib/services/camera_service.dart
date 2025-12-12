import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

class CameraService {
  static final CameraService _instance = CameraService._internal();
  factory CameraService() => _instance;
  CameraService._internal();

  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;

  Future<bool> initialize() async {
    if (_isInitialized) return true;

    // Solicitar permiso de cámara
    var status = await Permission.camera.request();
    if (!status.isGranted) {
      return false;
    }

    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        return false;
      }

      // Usar cámara trasera por defecto
      final camera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras!.first,
      );

      _controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _controller!.initialize();
      _isInitialized = true;
      return true;
    } catch (e) {
      print('Error inicializando cámara: $e');
      return false;
    }
  }

  CameraController? get controller => _controller;

  Future<String?> capturarYLeerTexto() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      return null;
    }

    try {
      // Capturar imagen
      final XFile foto = await _controller!.takePicture();
      
      // Procesar con ML Kit OCR (versión 0.12.0)
      final inputImage = InputImage.fromFilePath(foto.path);
      
      // Usar TextRecognizer para español
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      
      await textRecognizer.close();
      
      // Eliminar archivo temporal
      await File(foto.path).delete();
      
      return recognizedText.text;
    } catch (e) {
      print('Error en OCR: $e');
      return null;
    }
  }

  Future<List<String>> detectarObjetos() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      return [];
    }

    try {
      // Capturar imagen
      final XFile foto = await _controller!.takePicture();
      
      // Procesar con ML Kit Object Detection (versión 0.12.0)
      final inputImage = InputImage.fromFilePath(foto.path);
      
      // Configurar opciones
      final options = ObjectDetectorOptions(
        mode: DetectionMode.single,
        classifyObjects: true,
        multipleObjects: true,
      );
      
      final objectDetector = ObjectDetector(options: options);
      final List<DetectedObject> objects = await objectDetector.processImage(inputImage);
      
      await objectDetector.close();
      
      // Eliminar archivo temporal
      await File(foto.path).delete();
      
      // Extraer nombres de objetos detectados
      List<String> objetosDetectados = [];
      for (var obj in objects) {
        for (var label in obj.labels) {
          objetosDetectados.add('${label.text} (${(label.confidence * 100).toInt()}%)');
        }
      }
      
      return objetosDetectados;
    } catch (e) {
      print('Error detectando objetos: $e');
      return [];
    }
  }

  Future<int> buscarSemaforos() async {
    final objetos = await detectarObjetos();
    
    // Buscar "traffic light" en los objetos detectados
    int count = 0;
    for (var obj in objetos) {
      if (obj.toLowerCase().contains('traffic') || 
          obj.toLowerCase().contains('light') ||
          obj.toLowerCase().contains('semáforo')) {
        count++;
      }
    }
    
    return count;
  }

  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
    _isInitialized = false;
  }
}