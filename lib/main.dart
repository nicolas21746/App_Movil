import 'dart:convert'; //Esto se necesita para el backend
import 'package:http/http.dart' as http;
import 'package:app_de_chats/pages/registro.dart';
import 'package:flutter/material.dart';

void main() => runApp(Loginapp());

String? username;

class Loginapp extends StatelessWidget {
  const Loginapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chats en linea',
      home: LoginPage(),
      routes: <String, WidgetBuilder>{
        '/registro': (BuildContext context) => Registro(),
        '/LoginPage': (BuildContext context) => LoginPage(),
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController controllerUser = TextEditingController();
  TextEditingController controllerPass = TextEditingController();
  TextEditingController controllerEmail = TextEditingController();

  String mensaje = '';

  Future<void> login() async {
    final response =await http.post(
      Uri.parse("http://"),  //   Aqui va la ip de la pagina o la ip del computador ell backend
    body: {
      "username": controllerUser.text, //"Nombre que esta en la base de datos"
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

      Navigator.pushReplacementNamed(context, '/registro');
    } else {
      setState(() {
        mensaje = "Error en el registro: ${response.body}";
      });
  }





    /*
    var datauser = json.decode(response.body);

    if (datauser.length == 0) {
      setState(() {
        mensaje="usuario o contraseña incorrecta";
      });
    } else {
        if (datauser[0]['nivel']== 'admin'){
          Navigator.pushReplacementNamed(context, '/admin');
        } else if (datauser[0]['nivel']=='users'){
          Navigator.pushReplacementNamed(context, '/registro');
        }
        setState(() {
          username= datauser[0]['username'];
        });
      }
      return datauser;  */

    /*// Simulación de respuesta sin backend
    await Future.delayed(Duration(seconds: 1)); 

    var datauser = [
      {"username": controllerUser.text, "nivel": "users"},
    ];

    if (controllerUser.text != "test" || controllerPass.text != "1234") {
      setState(() {
        mensaje = "usuario o contraseña incorrecta";
      });
    } else {
      if (!mounted) return []; 
      if (datauser[0]['nivel'] == 'admin') {
        Navigator.pushReplacementNamed(context, '/admin');
      } else if (datauser[0]['nivel'] == 'users') {
        Navigator.pushReplacementNamed(context, '/registro');
      }
      setState(() {
        username = datauser[0]['username'] ?? '';
      });
    }
    return datauser;*/
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, //si pongo false el teclado va tapar el email o contraseña
      body: Form(
        child: Container(
          color: Colors.white,
          height: MediaQuery.of(context).size.height, 
          width: MediaQuery.of(context).size.width,

          child : SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,),
          
          /*decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/imagenes/Digital.jpg"),
              fit: BoxFit.cover
              ),
          ),*/
          child: Column(
            children: <Widget>[
              Container(
                padding: EdgeInsets.only(top: 77.0),
                width: 170.0,
                height: 170.0,
                decoration: BoxDecoration(shape: BoxShape.circle),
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
                height: MediaQuery.of(context).size.height / 2,
                width: MediaQuery.of(context).size.width / 1,
                padding: EdgeInsets.only(top: 93),
                child: Column(
                  children: <Widget>[
                    //Este es la parte de usuario 
                    Container(
                      width: MediaQuery.of(context).size.height / 1.2,
                      padding: EdgeInsets.only(
                        top: 4,
                        left: 16,
                        right: 16,
                        bottom: 4,
                      ),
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
                          icon: Icon(Icons.email, color: Colors.black),
                          hintText: 'Usuario',
                        ),
                      ),
                    ),
                    Container(
                      //Este es el del password
                      width: MediaQuery.of(context).size.width / 1.0,
                      height: 50,
                      margin: EdgeInsets.only(top: 32),
                      padding: EdgeInsets.only(
                        top: 4,
                        left: 16,
                        right: 16,
                        bottom: 4,
                      ),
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
                          hintText: 'password',
                        ),
                      ),
                    ),
                    Container(
                      //Este es el del password
                      width: MediaQuery.of(context).size.width / 1.0,
                      height: 50,
                      margin: EdgeInsets.only(top: 32),
                      padding: EdgeInsets.only(
                        top: 4,
                        left: 16,
                        right: 16,
                        bottom: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(50)),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 5),
                        ],
                      ),
                      child: TextField(
                        controller: controllerEmail,
                        obscureText: false,
                        decoration: InputDecoration(
                          icon: Icon(Icons.vpn_key, color: Colors.black),
                          hintText: 'Email',
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6, right: 12),
                        child: Text(
                          'Olvide mi password',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                    
                    Spacer(), //un espacio predeterminado 
                    //SizedBox(height: 40), //Espacio designado
                    ElevatedButton(
                      onPressed: () {
                        login();
                        //Navigator.pop(context);
                      },
                      
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orangeAccent, // color del botón
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.0,), // bordes redondeados
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        "Ingresar",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                    Text(
                      mensaje,
                      style: TextStyle(fontSize: 25.0, color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    )
    );
  }
}
