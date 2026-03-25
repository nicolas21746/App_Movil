import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app_de_chats/websocket_service.dart';

class ChatPage extends StatefulWidget {
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final WebSocketService ws = WebSocketService();
  final TextEditingController controller = TextEditingController();

  List<String> messages = [];
  String username = "Flavio"; // puedes cambiarlo

  @override
  void initState() {
    super.initState();

    // Conectamos al WebSocket una sola vez
    ws.connect((message) {
      final data = jsonDecode(message);
      if (mounted) {
        setState(() {
          // Mejoramos el formato del mensaje
          String sender = data['sender'] ?? 'Sistema';
          String content =
              data['content'] ??
              (data['type'] == 'JOIN' ? 'se ha unido' : 'ha salido');
          messages.add("$sender: $content");
        });
      }
    });

    // Esperamos un momento a que la conexión esté lista para añadir al usuario
    Future.delayed(const Duration(milliseconds: 500), () {
      ws.addUser(username);
    });
  }

  @override
  void dispose() {
    ws.disconnect();
    super.dispose();
  }

  void send() {
    if (controller.text.isEmpty) return;

    ws.sendMessage(username, controller.text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Chat WebSocket")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (_, index) => ListTile(title: Text(messages[index])),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: "Escribe un mensaje...",
                  ),
                ),
              ),
              IconButton(icon: const Icon(Icons.send), onPressed: send),
            ],
          ),
        ],
      ),
    );
  }
}
