class UserModel {
  final String nombre;
  final String email;
  final String password;
  final String telefono;
  final String fechaRegistro;

  UserModel({
    required this.nombre,
    required this.email,
    required this.password,
    required this.telefono,
    required this.fechaRegistro,
  });

  // Convertir a Map para almacenamiento
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'email': email,
      'password': password,
      'telefono': telefono,
      'fechaRegistro': fechaRegistro,
    };
  }

  // Crear desde Map
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      nombre: map['nombre'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      telefono: map['telefono'] ?? '',
      fechaRegistro: map['fechaRegistro'] ?? '',
    );
  }

  // Usuarios de prueba (hardcoded)
  static List<UserModel> usuariosPrueba = [
    UserModel(
      nombre: 'Juan Pérez García',
      email: 'juan@correo.com',
      password: 'juan1234',
      telefono: '+593987654321',
      fechaRegistro: '3 de marzo, 2024',
    ),
    UserModel(
      nombre: 'María López Fernández',
      email: 'maria@email.com',
      password: 'maria456',
      telefono: '+593912345678',
      fechaRegistro: '20 de mayo, 2024',
    ),
  ];
}