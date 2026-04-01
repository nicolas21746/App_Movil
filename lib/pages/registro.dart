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
    print("🚀 Iniciando registro...");

    if (controllerUser.text.isEmpty ||
        controllerPass.text.isEmpty ||
        controllerEmail.text.isEmpty) {
      print("⚠️ Campos vacíos");
      setState(() => mensaje = "Por favor, llena todos los campos");
      return;
    }

    setState(() => cargando = true);

    try {
      final url = "http://10.0.2.2:8080/users";

      final body = {
        "username": controllerUser.text,
        "password": controllerPass.text,
        "email": controllerEmail.text,
      };

      print("📡 URL: $url");
      print("📦 BODY: $body");

      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      print("📥 STATUS: ${response.statusCode}");
      print("📥 RESPONSE: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ Registro exitoso");

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("¡Cuenta creada con éxito! Inicia sesión."),
          ),
        );

        print("➡️ Navegando a login...");

        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      } else {
        print("❌ Error backend");
        setState(() => mensaje = "Error: ${response.body}");
      }
    } catch (e, stack) {
      print("💥 EXCEPCIÓN: $e");
      print("🧠 STACK: $stack");

      setState(() => mensaje = "Error de conexión con el servidor");
    } finally {
      if (mounted) {
        setState(() => cargando = false);
      }
    }
  }

  @override
  void dispose() {
    controllerUser.dispose();
    controllerPass.dispose();
    controllerEmail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Crear Cuenta"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color.fromARGB(255, 104, 122, 254),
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
                color: Color.fromARGB(255, 104, 122, 254),
              ),
            ),

            const SizedBox(height: 30),

            _campoTexto(controllerUser, Icons.person, "Usuario"),
            _campoTexto(controllerEmail, Icons.email, "Email"),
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
                      backgroundColor: const Color.fromARGB(255, 104, 122, 254),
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
                      style: TextStyle(color: Colors.white),
                    ),
                  ),

            const SizedBox(height: 15),

            TextButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: const Text("¿Ya tienes cuenta? Inicia sesión"),
            ),

            const SizedBox(height: 10),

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
          icon: Icon(icon, color: const Color.fromARGB(255, 104, 122, 254)),
          hintText: hint,
          border: InputBorder.none,
        ),
      ),
    );
  }
}
