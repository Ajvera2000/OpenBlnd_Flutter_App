import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:typed_data';
import 'dart:io';

class FaceIDService {
  static final FaceIDService _instance = FaceIDService._internal();
  factory FaceIDService() => _instance;
  FaceIDService._internal();

  CameraController? _controller;
  List<CameraDescription>? _cameras;

  Future<bool> initialize() async {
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

      // Usar cámara FRONTAL para Face ID
      final camera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras!.first,
      );

      _controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();
      return true;
    } catch (e) {
      print('Error inicializando Face ID: $e');
      return false;
    }
  }

  CameraController? get controller => _controller;

  Future<Uint8List?> capturarRostro() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      return null;
    }

    try {
      // Capturar foto del rostro
      final XFile foto = await _controller!.takePicture();
      
      // Leer bytes de la foto
      final bytes = await File(foto.path).readAsBytes();
      
      // Eliminar archivo temporal
      await File(foto.path).delete();
      
      return bytes;
    } catch (e) {
      print('Error capturando rostro: $e');
      return null;
    }
  }

  // Simular reconocimiento facial (en producción usarías ML Kit Face Detection)
  Future<bool> verificarRostro(Uint8List? faceData) async {
    if (faceData == null || faceData.isEmpty) {
      return false;
    }

    // Simular proceso de verificación (2 segundos)
    await Future.delayed(Duration(seconds: 2));
    
    // Por ahora siempre devuelve true (reconocido)
    // En producción compararías con datos biométricos guardados
    return true;
  }

  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
  }
}