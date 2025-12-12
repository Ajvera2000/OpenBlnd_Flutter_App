import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../services/auth_service.dart';
import '../services/tts_service.dart';
import '../services/camera_service.dart';
import '../services/location_service.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _authService = AuthService();
  final _tts = TTSService();
  final _cameraService = CameraService();
  final _locationService = LocationService();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _tts.initialize();
    _cameraService.initialize();
    
    final usuario = _authService.usuarioActual;
    if (usuario != null) {
      Future.delayed(Duration(milliseconds: 500), () {
        _tts.speak(
          'Bienvenido ${usuario.nombre.split(' ')[0]}. '
          'En pantalla tienes cuatro funciones principales: '
          'Leer texto, Ubicación, Ver entorno, y Buscar semáforo.'
        );
      });
    }
  }

  Future<void> _logout() async {
    _tts.speak('Cerrando sesión. Hasta pronto.');
    await _authService.logout();
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  // ==================== LEER TEXTO (OCR) ====================
  Future<void> _leerTexto() async {
    if (_isProcessing) return;
    
    setState(() => _isProcessing = true);
    _tts.speak('Abriendo cámara para leer texto');
    
    // Mostrar pantalla de cámara
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CameraScreen(
          titulo: 'Leer Texto',
          instruccion: 'Enfoca el texto que deseas leer',
          onCapture: () async {
            _tts.speak('Procesando texto. Esto puede tardar unos segundos.');
            final texto = await _cameraService.capturarYLeerTexto();
            return texto;
          },
        ),
      ),
    );
    
    setState(() => _isProcessing = false);
    
    if (resultado != null && resultado.isNotEmpty) {
      _mostrarResultado('Texto detectado', resultado);
      _tts.speak('Texto encontrado: ${resultado.substring(0, resultado.length > 200 ? 200 : resultado.length)}');
    } else {
      _tts.speak('No se detectó texto. Intenta con mejor iluminación');
    }
  }

  // ==================== UBICACIÓN GPS ====================
  Future<void> _obtenerUbicacion() async {
    if (_isProcessing) return;
    
    setState(() => _isProcessing = true);
    _tts.speak('Obteniendo tu ubicación');
    
    final resultado = await _locationService.obtenerUbicacion();
    
    setState(() => _isProcessing = false);
    
    if (resultado['exito']) {
      final direccion = resultado['direccion'] ?? 'Ubicación obtenida';
      _mostrarResultado('Tu ubicación', direccion);
      _tts.speak('Estás en: $direccion');
    } else {
      _tts.speak(resultado['mensaje'] ?? 'No se pudo obtener la ubicación');
    }
  }

  // ==================== VER ENTORNO ====================
  Future<void> _verEntorno() async {
    if (_isProcessing) return;
    
    setState(() => _isProcessing = true);
    _tts.speak('Abriendo cámara para ver entorno');
    
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CameraScreen(
          titulo: 'Ver Entorno',
          instruccion: 'Apunta la cámara a lo que quieres identificar',
          onCapture: () async {
            _tts.speak('Analizando entorno');
            final objetos = await _cameraService.detectarObjetos();
            return objetos.isNotEmpty ? objetos.join('\n') : null;
          },
        ),
      ),
    );
    
    setState(() => _isProcessing = false);
    
    if (resultado != null && resultado.isNotEmpty) {
      _mostrarResultado('Objetos detectados', resultado);
      final objetosNombres = resultado.split('\n').map((o) => o.split('(')[0].trim()).join(', ');
      _tts.speak('Detecté: $objetosNombres');
    } else {
      _tts.speak('No detecté objetos. Intenta con mejor iluminación');
    }
  }

  // ==================== BUSCAR SEMÁFORO ====================
  Future<void> _buscarSemaforo() async {
    if (_isProcessing) return;
    
    setState(() => _isProcessing = true);
    _tts.speak('Buscando semáforos');
    
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CameraScreen(
          titulo: 'Buscar Semáforo',
          instruccion: 'Apunta hacia la calle',
          onCapture: () async {
            _tts.speak('Buscando semáforos');
            final cantidad = await _cameraService.buscarSemaforos();
            return cantidad > 0 ? 'Encontré $cantidad semáforo${cantidad > 1 ? 's' : ''}' : null;
          },
        ),
      ),
    );
    
    setState(() => _isProcessing = false);
    
    if (resultado != null) {
      _mostrarResultado('Semáforos', resultado);
      _tts.speak(resultado);
    } else {
      _tts.speak('No detecté semáforos en esta dirección');
    }
  }

  void _mostrarResultado(String titulo, String contenido) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF1E293B),
        title: Text(
          titulo,
          style: TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Text(
            contenido,
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cerrar', style: TextStyle(color: Color(0xFF6366F1))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = _authService.usuarioActual;
    final nombre = usuario?.nombre.split(' ')[0] ?? 'Usuario';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF1E293B),
        elevation: 2,
        title: Row(
          children: [
            Text('👁️', style: TextStyle(fontSize: 28)),
            SizedBox(width: 10),
            Text('OpenBlind', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, size: 28, color: Colors.redAccent),
            onPressed: _logout,
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hola, $nombre',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  foreground: Paint()
                    ..shader = LinearGradient(
                      colors: [Color(0xFFA78BFA), Color(0xFFF59E0B)],
                    ).createShader(Rect.fromLTWH(0, 0, 200, 70)),
                ),
              ),
              
              SizedBox(height: 8),
              
              Text(
                'Toca una función para comenzar',
                style: TextStyle(fontSize: 18, color: Colors.white60),
              ),
              
              SizedBox(height: 30),
              
              if (_isProcessing)
                Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: Color(0xFF6366F1)),
                      SizedBox(height: 10),
                      Text('Procesando...', style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              
              GridView.count(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 0.85,
                children: [
                  _buildFeatureCard(
                    title: 'Leer por mí',
                    description: 'OCR y lectura de texto',
                    icon: '📄',
                    gradient: [Color(0xFFF093FB), Color(0xFFF5576C)],
                    onTap: _leerTexto,
                  ),
                  _buildFeatureCard(
                    title: '¿Dónde estoy?',
                    description: 'GPS y dirección',
                    icon: '📍',
                    gradient: [Color(0xFF4FACFE), Color(0xFF00F2FE)],
                    onTap: _obtenerUbicacion,
                  ),
                  _buildFeatureCard(
                    title: 'Ver por mí',
                    description: 'Detección de objetos',
                    icon: '👁️',
                    gradient: [Color(0xFF667EEA), Color(0xFF764BA2)],
                    onTap: _verEntorno,
                  ),
                  _buildFeatureCard(
                    title: 'Buscar semáforo',
                    description: 'Localizar semáforos',
                    icon: '🚦',
                    gradient: [Color(0xFF43E97B), Color(0xFF38F9D7)],
                    onTap: _buscarSemaforo,
                  ),
                ],
              ),
              
              SizedBox(height: 30),
              
              Text(
                'Más opciones',
                style: TextStyle(fontSize: 22, color: Colors.white70, fontWeight: FontWeight.bold),
              ),
              
              SizedBox(height: 15),
              
              _buildSecondaryOption(
                title: 'Tutorial',
                icon: Icons.school,
                onTap: () {
                  _tts.speak(
                    'Tutorial de OpenBlind. Usa las cuatro funciones principales '
                    'para leer textos, obtener ubicación, ver tu entorno, o buscar semáforos. '
                    'Todas las funciones incluyen guía de voz.'
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String description,
    required String icon,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return Semantics(
      label: '$title. $description. Toca para activar.',
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradient),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: gradient[0].withOpacity(0.3),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(icon, style: TextStyle(fontSize: 50)),
                SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.9)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryOption({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Semantics(
      label: '$title. Toca para abrir.',
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Color(0xFF1E293B),
            border: Border.all(color: Color(0xFF475569), width: 2),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              Icon(icon, size: 32, color: Color(0xFF6366F1)),
              SizedBox(width: 15),
              Text(
                title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Spacer(),
              Icon(Icons.arrow_forward_ios, color: Colors.white54),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cameraService.dispose();
    super.dispose();
  }
}

// ==================== PANTALLA DE CÁMARA ====================
class CameraScreen extends StatefulWidget {
  final String titulo;
  final String instruccion;
  final Future<String?> Function() onCapture;

  const CameraScreen({
    required this.titulo,
    required this.instruccion,
    required this.onCapture,
  });

  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final _cameraService = CameraService();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _cameraService.initialize();
  }

  Future<void> _capturar() async {
    if (_isProcessing) return;
    
    setState(() => _isProcessing = true);
    
    final resultado = await widget.onCapture();
    
    if (mounted) {
      Navigator.pop(context, resultado);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.titulo),
      ),
      body: _cameraService.controller != null && 
             _cameraService.controller!.value.isInitialized
          ? Stack(
              children: [
                CameraPreview(_cameraService.controller!),
                
                // Instrucción
                Positioned(
                  top: 20,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      widget.instruccion,
                      style: TextStyle(color: Colors.white, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                
                // Botón capturar
                if (!_isProcessing)
                  Positioned(
                    bottom: 40,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: FloatingActionButton.extended(
                        onPressed: _capturar,
                        backgroundColor: Color(0xFF6366F1),
                        icon: Icon(Icons.camera, size: 30),
                        label: Text('Capturar', style: TextStyle(fontSize: 18)),
                      ),
                    ),
                  ),
                
                // Indicador de procesamiento
                if (_isProcessing)
                  Center(
                    child: Container(
                      padding: EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 15),
                          Text(
                            'Procesando...',
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            )
          : Center(child: CircularProgressIndicator()),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}