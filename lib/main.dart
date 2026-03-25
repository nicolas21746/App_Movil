import 'package:flutter/material.dart';
import 'package:app_de_chats/pages/login.dart';
import 'package:app_de_chats/pages/registro.dart';

void main() => runApp(Myapp());

class Myapp extends StatelessWidget {
  const Myapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chats en línea',
      home: Registro(),
      routes: <String, WidgetBuilder>{
        '/registro': (BuildContext context) => Registro(),
        '/login': (BuildContext context) => Login(),
      },
    );
  }
}