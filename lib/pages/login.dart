import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:app_de_chats/style/style.dart';

// Variables globales
String? username;
String? email;

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  // 1. Controladores y variables de estado (Deben ir aquí)
  TextEditingController controllerUser = TextEditingController();
  TextEditingController controllerPass = TextEditingController();
  String mensaje = '';

  // 2. Función para conectar con el backend
  Future<void> iniciarSesion() async {
    // Validaciones locales
    if (controllerUser.text.isEmpty || controllerPass.text.isEmpty) {
      setState(() => mensaje = "Completa todos los campos");
      return;
    }

    if (controllerPass.text.length < 6) {
      setState(() => mensaje = "Mínimo 8 caracteres");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("http://10.0.2.2:8080/users/login"), // Tu IP de backend
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": controllerUser.text,
          "password": controllerPass.text,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          mensaje = "Inicio de sesión exitoso";
          username = controllerUser.text;
        });

        if (!mounted) return;
        // Navegamos al chat pasando el nombre como argumento
        Navigator.pushReplacementNamed(
          context,
          '/chat',
          arguments: controllerUser.text,
        );
      } else if (response.statusCode == 401) {
        setState(() => mensaje = "Usuario o contraseña incorrectos");
      } else {
        setState(() => mensaje = "Error: ${response.statusCode}");
      }
    } catch (e) {
      setState(() => mensaje = "Error de conexión con el servidor");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            children: <Widget>[
              // Avatar
              Container(
                padding: const EdgeInsets.only(top: 70.0),
                width: 170.0,
                height: 170.0,
                child: const CircleAvatar(
                  backgroundColor: Color(0xFFF1F7F3),
                  child: Icon(Icons.person, size: 80, color: Colors.grey),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 30,
                ),
                child: Column(
                  children: [
                    // Campo Usuario
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: AppStyles.inputContainerDecoration,
                      child: TextField(
                        controller: controllerUser,
                        decoration: const InputDecoration(
                          icon: Icon(Icons.person, color: Colors.black),
                          hintText: 'Nombre de usuario',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Campo Contraseña
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: AppStyles.inputContainerDecoration,
                      child: TextField(
                        controller: controllerPass,
                        obscureText: true,
                        decoration: const InputDecoration(
                          icon: Icon(Icons.vpn_key, color: Colors.black),
                          hintText: 'Contraseña',
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Botón Iniciar Sesión
                    ElevatedButton(
                      onPressed: iniciarSesion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(
                          255,
                          104,
                          122,
                          254,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.0),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 50,
                          vertical: 15,
                        ),
                      ),
                      child: const Text(
                        "Iniciar sesión",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Mensaje de Error
                    Text(
                      mensaje,
                      style: const TextStyle(fontSize: 16.0, color: Colors.red),
                    ),

                    // Ir a Registro
                    TextButton(
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/registro'),
                      child: const Text("¿No tienes cuenta? Regístrate aquí"),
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
}
