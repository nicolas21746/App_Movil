import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController controllerUser = TextEditingController();
  final TextEditingController controllerPass = TextEditingController();
  String mensaje = '';

  Future<void> login() async {
    try {
      final response = await http
          .post(
            Uri.parse("http://10.0.2.2:8080/users/login"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "username": controllerUser.text,
              "password": controllerPass.text,
            }),
          )
          .timeout(const Duration(seconds: 10)); // Evita que la app se congele

      if (!mounted) return; // Evita errores si el usuario cerró la pantalla

      if (response.statusCode == 200) {
        // Navegamos pasando el nombre de usuario para el chat
        Navigator.pushReplacementNamed(
          context,
          '/chat',
          arguments: controllerUser.text,
        );
      } else {
        setState(() => mensaje = "Credenciales incorrectas");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => mensaje = "Error: Verifica tu conexión y el servidor");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 80),
            const CircleAvatar(
              radius: 70,
              backgroundColor: Color(0xFFF1F7F3),
              child: Icon(Icons.person, size: 80, color: Colors.orangeAccent),
              // Usa tu AssetImage aquí si ya tienes la imagen
            ),
            const SizedBox(height: 40),
            _campoTexto(controllerUser, Icons.person, "Usuario"),
            _campoTexto(
              controllerPass,
              Icons.lock,
              "Password",
              esPassword: true,
            ),

            TextButton(
              onPressed: () {},
              child: const Text(
                '¿Olvidaste tu contraseña?',
                style: TextStyle(color: Colors.grey),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: login,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 100,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                "Ingresar",
                style: TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 20),

            // Botón para ir a registro si no tiene cuenta
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/registro'),
              child: const Text("¿No tienes cuenta? Regístrate aquí"),
            ),

            Text(mensaje, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }

  Widget _campoTexto(
    TextEditingController controller,
    IconData icon,
    String hint, {
    bool esPassword = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        color: Colors.white,
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),
      child: TextField(
        controller: controller,
        obscureText: esPassword,
        decoration: InputDecoration(
          icon: Icon(icon, color: Colors.orangeAccent),
          hintText: hint,
          border: InputBorder.none,
        ),
      ),
    );
  }
}
