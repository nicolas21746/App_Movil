import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthResult {
  final bool success;
  final String message;
  AuthResult(this.success, this.message);
}

class AuthService {
  // Configuración del Backend 
  //static const String baseUrl = "http://10.0.2.2:8080";
  static const String baseUrl = "http://10.0.2.2:3000"; //para Mockoon

  // --- LÓGICA DE LOGIN MODULARIZADA ---
  static Future<AuthResult> login(String username, String password) async {
    // 1. Validaciones de Negocio
    if (username.isEmpty || password.isEmpty) {
      return AuthResult(false, "Completa todos los campos");
    }
    if (password.length < 6) {
      return AuthResult(false, "La contraseña debe tener al menos 6 caracteres");
    }

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/users/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"username": username, "password": password}),
      );

      if (response.statusCode == 200) {
        return AuthResult(true, "Inicio de sesión exitoso");
      } else if (response.statusCode == 401) {
        return AuthResult(false, "Usuario o contraseña incorrectos");
      } else {
        return AuthResult(false, "Error del servidor: ${response.statusCode}");
      }
    } catch (e) {
      return AuthResult(false, "Sin conexión con el servidor");
    }
  }

  // --- LÓGICA DE REGISTRO MODULARIZADA ---
  static Future<AuthResult> register(String user, String pass, String email) async {
    if (user.isEmpty || pass.isEmpty || email.isEmpty) {
      return AuthResult(false, "Por favor, llena todos los campos");
    }

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/users"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"username": user, "password": pass, "email": email}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return AuthResult(true, "¡Cuenta creada con éxito!");
      } else {
        return AuthResult(false, "Error al registrar: ${response.body}");
      }
    } catch (e) {
      return AuthResult(false, "Error de conexión con el servidor");
    }
  }
}