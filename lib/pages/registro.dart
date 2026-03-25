import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class Registro extends StatefulWidget {
  const Registro({super.key});

  @override
  State<Registro> createState() => _RegistroState();
}

class _RegistroState extends State<Registro> {
  final TextEditingController controllerUser = TextEditingController();
  final TextEditingController controllerPass = TextEditingController();
  final TextEditingController controllerEmail = TextEditingController();

  String mensaje = '';
  bool cargando = false;

  Future<void> registrarUsuario() async {
    // Validación básica
    if (controllerUser.text.isEmpty ||
        controllerPass.text.isEmpty ||
        controllerEmail.text.isEmpty) {
      setState(() => mensaje = "Por favor, llena todos los campos");
      return;
    }

    setState(() => cargando = true);

    try {
      final response = await http.post(
        Uri.parse("http://10.0.2.2:8080/users"), // Tu endpoint de creación
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": controllerUser.text,
          "password": controllerPass.text,
          "email": controllerEmail.text,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("¡Cuenta creada con éxito! Inicia sesión."),
          ),
        );
        // Regresamos al Login para que el usuario entre con sus nuevas credenciales
        Navigator.pop(context);
      } else {
        setState(() => mensaje = "Error: ${response.body}");
      }
    } catch (e) {
      setState(() => mensaje = "Error de conexión con el servidor");
    } finally {
      setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Crear Cuenta"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.orangeAccent,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              "Regístrate",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.orangeAccent,
              ),
            ),
            const SizedBox(height: 30),

            _campoTexto(controllerUser, Icons.person, "Nombre de usuario"),
            _campoTexto(controllerEmail, Icons.email, "Correo electrónico"),
            _campoTexto(
              controllerPass,
              Icons.lock,
              "Contraseña",
              esPassword: true,
            ),

            const SizedBox(height: 30),

            cargando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: registrarUsuario,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 80,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      "Registrarme",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),

            const SizedBox(height: 20),
            Text(
              mensaje,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Widget reutilizable (puedes moverlo a un archivo separado después)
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
