import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_model.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // Lista de usuarios registrados (en memoria + persistente)
  List<UserModel> _usuarios = [...UserModel.usuariosPrueba];
  UserModel? _usuarioActual;

  UserModel? get usuarioActual => _usuarioActual;

  // Inicializar servicio y cargar usuarios guardados
  Future<void> initialize() async {
    await _cargarUsuarios();
  }

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final usuario = _usuarios.firstWhere(
        (u) => u.email.toLowerCase() == email.toLowerCase() && u.password == password,
      );

      _usuarioActual = usuario;
      await _guardarSesion(usuario);

      return {
        'exito': true,
        'mensaje': 'Bienvenido ${usuario.nombre}',
        'usuario': usuario,
      };
    } catch (e) {
      // Verificar si el email existe
      final emailExiste = _usuarios.any((u) => u.email.toLowerCase() == email.toLowerCase());

      return {
        'exito': false,
        'mensaje': emailExiste ? 'Contraseña incorrecta' : 'El correo no está registrado',
      };
    }
  }

  // Registro
  Future<Map<String, dynamic>> registrar({
    required String nombre,
    required String email,
    required String password,
    required String telefono,
  }) async {
    // Verificar si el email ya existe
    final emailExiste = _usuarios.any((u) => u.email.toLowerCase() == email.toLowerCase());

    if (emailExiste) {
      return {
        'exito': false,
        'mensaje': 'Este correo ya está registrado',
      };
    }

    // Crear nuevo usuario
    final nuevoUsuario = UserModel(
      nombre: nombre,
      email: email,
      password: password,
      telefono: telefono,
      fechaRegistro: DateTime.now().toString().split(' ')[0],
    );

    _usuarios.add(nuevoUsuario);
    await _guardarUsuarios();

    _usuarioActual = nuevoUsuario;
    await _guardarSesion(nuevoUsuario);

    return {
      'exito': true,
      'mensaje': 'Registro exitoso',
      'usuario': nuevoUsuario,
    };
  }

  // Cerrar sesión
  Future<void> logout() async {
    _usuarioActual = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('sesion_actual');
  }

  // Verificar si hay sesión activa
  Future<bool> verificarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    final sesionJson = prefs.getString('sesion_actual');

    if (sesionJson != null) {
      final sesionMap = json.decode(sesionJson);
      _usuarioActual = UserModel.fromMap(sesionMap);
      return true;
    }

    return false;
  }

  // Guardar sesión actual
  Future<void> _guardarSesion(UserModel usuario) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sesion_actual', json.encode(usuario.toMap()));
  }

  // Guardar lista de usuarios
  Future<void> _guardarUsuarios() async {
    final prefs = await SharedPreferences.getInstance();
    final usuariosJson = _usuarios.map((u) => json.encode(u.toMap())).toList();
    await prefs.setStringList('usuarios', usuariosJson);
  }

  // Cargar usuarios guardados
  Future<void> _cargarUsuarios() async {
    final prefs = await SharedPreferences.getInstance();
    final usuariosJson = prefs.getStringList('usuarios');

    if (usuariosJson != null) {
      _usuarios = usuariosJson.map((jsonStr) {
        final map = json.decode(jsonStr);
        return UserModel.fromMap(map);
      }).toList();
    }
  }
}