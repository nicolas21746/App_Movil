import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

String? username;

class Registro extends StatefulWidget {
  const Registro({super.key});

  @override
  State<Registro> createState() => _RegistroState();
}

class _RegistroState extends State<Registro> {
  TextEditingController controllerUser = TextEditingController();
  TextEditingController controllerPass = TextEditingController();
  TextEditingController controllerEmail = TextEditingController();

  String mensaje = '';

  Future<void> registrar() async {
    // Validaciones antes de enviar al backend
    if (!controllerEmail.text.contains('@')) {
      setState(() {
        mensaje = "El correo debe contener @";
      });
      return;
    }

    if (controllerPass.text.contains(' ')) {
      setState(() {
        mensaje = "La contraseña no puede tener espacios";
      });
      return;
    }

    if (controllerPass.text.length < 8) {
      setState(() {
        mensaje = "La contraseña debe tener al menos 8 caracteres";
      });
      return;
    }

    final response = await http.post(
      Uri.parse("http://"), // Aquí va la IP o URL del backend
      body: {
        "username": controllerUser.text,
        "password": controllerPass.text,
        "email": controllerEmail.text,
      },
    );

    if (response.statusCode == 200) {
      var datauser = json.decode(response.body);

      setState(() {
        mensaje = "Registro exitoso";
        username = datauser['username'];
      });

      Navigator.pushReplacementNamed(context, '/login');
    } else {
      setState(() {
        mensaje = "Error en el registro: ${response.body}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Form(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            children: <Widget>[
              Container(
                padding: EdgeInsets.only(top: 77.0),
                width: 170.0,
                height: 170.0,
                child: CircleAvatar(
                  backgroundColor: Color(0xFFF1F7F3),
                  child: Image(
                    width: 135,
                    height: 135,
                    image: AssetImage('assets/imagenes/Avatar.png'),
                  ),
                ),
              ),
              Container(
  width: MediaQuery.of(context).size.width,
  padding: EdgeInsets.only(top: 93),
  child: Column(
    children: <Widget>[
      // Usuario
      Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(50)),
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 5),
          ],
        ),
        child: TextFormField(
          controller: controllerUser,
          decoration: InputDecoration(
            icon: Icon(Icons.person, color: Colors.black),
            hintText: 'Usuario',
          ),
        ),
      ),
      // Password
      Container(
        width: MediaQuery.of(context).size.width,
        height: 50,
        margin: EdgeInsets.only(top: 32),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(50)),
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 5),
          ],
        ),
        child: TextField(
          controller: controllerPass,
          obscureText: true,
          decoration: InputDecoration(
            icon: Icon(Icons.vpn_key, color: Colors.black),
            hintText: 'Contraseña',
          ),
        ),
      ),
      // Email
      Container(
        width: MediaQuery.of(context).size.width,
        height: 50,
        margin: EdgeInsets.only(top: 32),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(50)),
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 5),
          ],
        ),
        child: TextField(
          controller: controllerEmail,
          decoration: InputDecoration(
            icon: Icon(Icons.email, color: Colors.black),
            hintText: 'Correo electrónico',
          ),
        ),
      ),
      SizedBox(height: 32), // en vez de Spacer()
      ElevatedButton(
        onPressed: registrar,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orangeAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.0),
          ),
          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
        ),
        child: Text(
          "Registrar",
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
      Text(
        mensaje,
        style: TextStyle(fontSize: 25.0, color: Colors.red),
      ),
      SizedBox(height: 20),
      TextButton(
        onPressed: () {
          Navigator.pushReplacementNamed(context, '/login');
        },
        child: Text(
          "¿Ya tienes cuenta? Inicia sesión",
          style: TextStyle(color: Colors.blue),
        ),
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