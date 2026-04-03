//import 'dart:convert';
import 'package:app_de_chats/services/auth_services.dart';
import 'package:app_de_chats/widgets/avatar.dart';
import 'package:app_de_chats/widgets/input.dart';
import 'package:app_de_chats/widgets/boton.dart';
import 'package:flutter/material.dart';

// Variables globales
String? username;
String? email;

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  // Controladores y variables de estado (Deben ir aquí)
  TextEditingController controllerUser = TextEditingController();
  TextEditingController controllerPass = TextEditingController();
  String mensaje = '';

  // Función para conectar con el backend
  Future<void> iniciarSesion() async {
    //llamamos al service para validacion
    final resultado = await AuthService.login(controllerUser.text, controllerPass.text);

    setState(() => mensaje = resultado.message);

    if (resultado.success) {
      if (!mounted) return;
      username = controllerUser.text; // Guardamos el nombre global
      Navigator.pushReplacementNamed(context, '/chat', arguments: username);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children:[
              const SizedBox(height:40),
              const CustomAvatar(),  //Llamando a avatar
              const SizedBox(height: 50),

              //Llamando al campo usuario
              CustomInput(
                controller: controllerUser,
                hintText: "Nombre de usuario",
                icon: Icons.person
              ),
              const SizedBox(height: 20),

              //Llamando al campo contraseña
              CustomInput(
                controller: controllerPass,
                hintText: "Contraseña",
                icon: Icons.vpn_key,
                isPassword: true,
              ),
              const SizedBox(height: 30),

              PrimaryButton(text: "Iniciar Sesión", onPressed: iniciarSesion),
              const SizedBox(height: 15),
              Text(mensaje, style: const TextStyle(color: Colors.red)),
              
              TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/registro'),
                child: const Text("¿No tienes cuenta? Regístrate aquí"),
                ),
              ],
          ),
        ),
      ),
    );
  }
}
