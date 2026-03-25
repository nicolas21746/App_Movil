import 'package:flutter/material.dart';
import 'package:app_de_chats/pages/login.dart';
import 'package:app_de_chats/pages/registro.dart';
import 'package:app_de_chats/pages/chat_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chats en línea',
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/registro': (context) => const Registro(),
        '/chat': (context) => ChatPage(),
      },
    );
  }
}
