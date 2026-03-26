import 'package:flutter/material.dart';

class AppStyles {
  static const Color primaryOrange = Color.fromARGB(255, 104, 122, 254);
  static const Color bgAvatar = Color(0xFFF1F7F3);
  static const Color white = Colors.white;

  static BoxDecoration inputContainerDecoration = BoxDecoration(
    borderRadius: const BorderRadius.all(Radius.circular(50)),
    color: white,
    boxShadow: [
      BoxShadow(color: Colors.black12, blurRadius: 5),
    ],
  );

  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: primaryOrange,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(30.0),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
  );

  static const TextStyle errorTextStyle = TextStyle(
    fontSize: 18.0, 
    color: Colors.red,
    fontWeight: FontWeight.bold,
  );
}