import 'package:flutter/material.dart';

class Registro extends StatelessWidget {
  const Registro({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ADMIN'),),
      body: Column(
        children: <Widget>[
          Text('Estamos en la pagina de ADMIN'),
          ElevatedButton(
            child: Text("Salir"),
            onPressed: (){
              Navigator.pushReplacementNamed(context, '/LoginPage');
            },
            )
        ],
      ),
    );
  }
}