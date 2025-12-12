import 'package:flutter/material.dart';
import '../widgets/voice_text_field.dart';
import '../services/auth_service.dart';
import '../services/tts_service.dart';
import 'dashboard_screen.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();
  final _tts = TTSService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tts.initialize();
    
    Future.delayed(Duration(milliseconds: 500), () {
      _tts.speak('Registro en OpenBlind. Usa los micrófonos para dictar cada campo.');
    });
  }

  Future<void> _register() async {
    final nombre = _nombreController.text.trim();
    final email = _emailController.text.trim();
    final telefono = _telefonoController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    // Validaciones
    if (nombre.isEmpty || email.isEmpty || telefono.isEmpty || password.isEmpty) {
      _tts.speak('Por favor completa todos los campos');
      _mostrarError('Por favor completa todos los campos');
      return;
    }

    if (password != confirmPassword) {
      _tts.speak('Las contraseñas no coinciden');
      _mostrarError('Las contraseñas no coinciden');
      return;
    }

    if (password.length < 8) {
      _tts.speak('La contraseña debe tener al menos 8 caracteres');
      _mostrarError('La contraseña debe tener al menos 8 caracteres');
      return;
    }

    setState(() => _isLoading = true);

    final resultado = await _authService.registrar(
      nombre: nombre,
      email: email,
      password: password,
      telefono: telefono,
    );

    setState(() => _isLoading = false);

    if (resultado['exito']) {
      _tts.speak('Bienvenido a OpenBlind. Redirigiendo al panel.');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DashboardScreen()),
      );
    } else {
      _tts.speak(resultado['mensaje']);
      _mostrarError(resultado['mensaje']);
    }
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 30),
          onPressed: () {
            _tts.speak('Volver al inicio de sesión');
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              // Logo
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: Text('👁️', style: TextStyle(fontSize: 50)),
                ),
              ),
              
              SizedBox(height: 20),
              
              Text(
                'Únete a OpenBlind',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  foreground: Paint()
                    ..shader = LinearGradient(
                      colors: [Color(0xFFA78BFA), Color(0xFFF59E0B)],
                    ).createShader(Rect.fromLTWH(0, 0, 200, 70)),
                ),
              ),
              
              SizedBox(height: 8),
              
              Text(
                'Crea tu cuenta gratuita',
                style: TextStyle(fontSize: 16, color: Colors.white60),
              ),
              
              SizedBox(height: 30),
              
              // Campo Nombre
              VoiceTextField(
                label: 'Nombre completo',
                controller: _nombreController,
                hint: 'Tu nombre completo',
                icon: Icons.person,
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
              
              // Campo Teléfono (NUEVO)
              VoiceTextField(
                label: 'Número de teléfono',
                controller: _telefonoController,
                keyboardType: TextInputType.phone,
                hint: '+593987654321',
                icon: Icons.phone,
              ),
              
              SizedBox(height: 20),
              
              // Campo Password
              VoiceTextField(
                label: 'Contraseña',
                controller: _passwordController,
                obscureText: true,
                hint: 'Mínimo 8 caracteres',
                icon: Icons.lock,
              ),
              
              SizedBox(height: 20),
              
              // Campo Confirmar Password
              VoiceTextField(
                label: 'Confirmar contraseña',
                controller: _confirmPasswordController,
                obscureText: true,
                hint: 'Repite tu contraseña',
                icon: Icons.lock_outline,
              ),
              
              SizedBox(height: 30),
              
              // Botón Registrar
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text('CREAR MI CUENTA', style: TextStyle(fontSize: 18)),
                ),
              ),
              
              SizedBox(height: 20),
              
              // Link a Login
              TextButton(
                onPressed: () {
                  _tts.speak('Volver al inicio de sesión');
                  Navigator.pop(context);
                },
                child: RichText(
                  text: TextSpan(
                    text: '¿Ya tienes cuenta? ',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                    children: [
                      TextSpan(
                        text: 'Inicia sesión',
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
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}