import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../widgets/voice_text_field.dart';
import '../services/auth_service.dart';
import '../services/tts_service.dart';
import '../services/faceid_service.dart';
import 'register_screen.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  final _tts = TTSService();
  final _faceIDService = FaceIDService();
  bool _isLoading = false;
  bool _showingFaceID = false;

  @override
  void initState() {
    super.initState();
    _authService.initialize();
    _tts.initialize();
    
    Future.delayed(Duration(milliseconds: 500), () {
      _tts.speak('Bienvenido a OpenBlind. Tu visión digital al mundo. Usa los botones de micrófono para dictar o Face ID para reconocimiento facial.');
    });
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _tts.speak('Por favor completa todos los campos');
      _mostrarError('Por favor completa todos los campos');
      return;
    }

    setState(() => _isLoading = true);

    final resultado = await _authService.login(email, password);

    setState(() => _isLoading = false);

    if (resultado['exito']) {
      _tts.speak(resultado['mensaje']);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DashboardScreen()),
      );
    } else {
      _tts.speak(resultado['mensaje']);
      _mostrarError(resultado['mensaje']);
    }
  }

  Future<void> _loginConFaceID() async {
    setState(() => _showingFaceID = true);
    _tts.speak('Iniciando Face ID. Posiciona tu rostro frente a la cámara.');

    // Inicializar Face ID
    bool inicializado = await _faceIDService.initialize();
    
    if (!inicializado) {
      _tts.speak('No se pudo acceder a la cámara frontal');
      setState(() => _showingFaceID = false);
      return;
    }

    // Mostrar modal de Face ID
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => FaceIDDialog(
        faceIDService: _faceIDService,
        onSuccess: () async {
          // Login exitoso con Face ID (usar primer usuario de prueba)
          final usuario = _authService.usuarioActual ?? 
                          await _authService.login('juan@correo.com', 'juan1234').then((r) => r['usuario']);
          
          Navigator.of(context).pop();
          _tts.speak('Rostro reconocido. Bienvenido');
          
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => DashboardScreen()),
          );
        },
        onCancel: () {
          Navigator.of(context).pop();
          _faceIDService.dispose();
          setState(() => _showingFaceID = false);
        },
      ),
    );
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje, style: TextStyle(fontSize: 16)),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 40),
              
              // Logo
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF6366F1).withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: Text('👁️', style: TextStyle(fontSize: 60)),
                ),
              ),
              
              SizedBox(height: 20),
              
              Text(
                'OpenBlind',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  foreground: Paint()
                    ..shader = LinearGradient(
                      colors: [Color(0xFFA78BFA), Color(0xFFF59E0B)],
                    ).createShader(Rect.fromLTWH(0, 0, 200, 70)),
                ),
              ),
              
              SizedBox(height: 8),
              
              Text(
                'Tu visión digital al mundo',
                style: TextStyle(fontSize: 16, color: Colors.white60),
              ),
              
              SizedBox(height: 40),
              
              // Botón Face ID
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _showingFaceID ? null : _loginConFaceID,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF8B5CF6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.face, size: 32),
                      SizedBox(width: 12),
                      Text(
                        'Iniciar con Face ID',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              
              SizedBox(height: 20),
              
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.white38)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('o continúa con', style: TextStyle(color: Colors.white60)),
                  ),
                  Expanded(child: Divider(color: Colors.white38)),
                ],
              ),
              
              SizedBox(height: 20),
              
              // Campo Email
              VoiceTextField(
                label: 'Correo electrónico',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                hint: 'tu@correo.com',
                icon: Icons.email,
              ),
              
              SizedBox(height: 20),
              
              // Campo Password
              VoiceTextField(
                label: 'Contraseña',
                controller: _passwordController,
                obscureText: true,
                hint: 'Tu contraseña',
                icon: Icons.lock,
              ),
              
              SizedBox(height: 30),
              
              // Botón Login
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text('INICIAR SESIÓN', style: TextStyle(fontSize: 18)),
                ),
              ),
              
              SizedBox(height: 20),
              
              TextButton(
                onPressed: () {
                  _tts.speak('Ir a registro');
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => RegisterScreen()),
                  );
                },
                child: RichText(
                  text: TextSpan(
                    text: '¿No tienes cuenta? ',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                    children: [
                      TextSpan(
                        text: 'Regístrate aquí',
                        style: TextStyle(
                          color: Color(0xFFF59E0B),
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              SizedBox(height: 30),
              
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Color(0xFF1E293B).withOpacity(0.5),
                  border: Border.all(color: Color(0xFFF59E0B), width: 2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      '👥 Usuarios de prueba',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF59E0B),
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'juan@correo.com / juan1234',
                      style: TextStyle(fontSize: 14, fontFamily: 'monospace'),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'maria@email.com / maria456',
                      style: TextStyle(fontSize: 14, fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}

// Widget del modal Face ID
class FaceIDDialog extends StatefulWidget {
  final FaceIDService faceIDService;
  final VoidCallback onSuccess;
  final VoidCallback onCancel;

  const FaceIDDialog({
    required this.faceIDService,
    required this.onSuccess,
    required this.onCancel,
  });

  @override
  _FaceIDDialogState createState() => _FaceIDDialogState();
}

class _FaceIDDialogState extends State<FaceIDDialog> {
  String _status = 'Posiciona tu rostro en el círculo';
  final _tts = TTSService();

  @override
  void initState() {
    super.initState();
    _iniciarReconocimiento();
  }

  Future<void> _iniciarReconocimiento() async {
    await Future.delayed(Duration(seconds: 2));
    
    setState(() => _status = 'Analizando rostro...');
    _tts.speak('Analizando rostro');
    
    // Capturar rostro
    final faceData = await widget.faceIDService.capturarRostro();
    
    // Verificar
    final reconocido = await widget.faceIDService.verificarRostro(faceData);
    
    if (reconocido) {
      setState(() => _status = '✓ Rostro reconocido');
      _tts.speak('Rostro reconocido');
      await Future.delayed(Duration(seconds: 1));
      widget.onSuccess();
    } else {
      setState(() => _status = '✗ No reconocido. Intenta de nuevo');
      _tts.speak('No te reconocí. Intenta de nuevo');
      await Future.delayed(Duration(seconds: 2));
      widget.onCancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Color(0xFF1E293B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Face ID',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFFA78BFA),
              ),
            ),
            SizedBox(height: 20),
            
            // Vista de cámara
            widget.faceIDService.controller != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: SizedBox(
                      height: 300,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CameraPreview(widget.faceIDService.controller!),
                          Container(
                            width: 250,
                            height: 250,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Color(0xFF8B5CF6),
                                width: 4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : CircularProgressIndicator(),
            
            SizedBox(height: 20),
            
            Text(
              _status,
              style: TextStyle(fontSize: 16, color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: 20),
            
            TextButton(
              onPressed: widget.onCancel,
              child: Text('Cancelar', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}