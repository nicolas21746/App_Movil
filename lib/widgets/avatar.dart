import 'package:flutter/material.dart';

class CustomAvatar extends StatelessWidget {
  final IconData icon;
  final double size;

  const CustomAvatar({super.key, this.icon = Icons.person, this.size = 80});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size * 0.75,
      backgroundColor: const Color(0xFFF1F7F3),
      child: Icon(icon, size: size, color: Colors.grey),
    );
  }
}