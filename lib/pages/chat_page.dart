import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app_de_chats/websocket_service.dart';
import 'package:app_de_chats/pages/menu.dart';

class ChatPage extends StatefulWidget {
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final WebSocketService ws = WebSocketService();
  final TextEditingController controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  //
  List<Map<String, String>> messages = [];

  String? username;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (username == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      username = (args != null) ? args as String : "Usuario";
    }
  }

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;

      print("🚀 Conectando WebSocket...");

      ws.connect((message) {
        //
        final data = message is String ? jsonDecode(message) : message;

        if (!mounted) return;

        setState(() {
          String sender = data['sender'] ?? 'Sistema';
          String content =
              data['content'] ??
              (data['type'] == 'JOIN' ? 'se ha unido' : 'ha salido');

          messages.add({"sender": sender, "content": content});
        });

        _scrollToBottom();
      });

      if (username != null) {
        ws.addUser(username!);
      }
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  void dispose() {
    ws.disconnect();
    controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void send() {
    if (controller.text.trim().isEmpty || username == null) return;

    ws.sendMessage(username!, controller.text.trim());
    controller.clear();
  }

  // faltaba esto de BURBUJAS
  Widget _buildMessage(Map<String, String> msg) {
    final isMe = msg["sender"] == username;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            constraints: const BoxConstraints(maxWidth: 250),
            decoration: BoxDecoration(
              color: isMe
                  ? const Color.fromARGB(255, 104, 122, 254)
                  : Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isMe)
                  Text(
                    msg["sender"] ?? "",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                Text(
                  msg["content"] ?? "",
                  style: TextStyle(color: isMe ? Colors.white : Colors.black),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Chat: $username"),
        backgroundColor: const Color.fromARGB(255, 104, 122, 254),
        foregroundColor: Colors.white,
      ),
      drawer: const Menulateral(),
      body: SafeArea(
        child: Column(
          children: [
            //lISTA DE MENSAJES
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(10),
                itemCount: messages.length,
                itemBuilder: (_, index) {
                  return _buildMessage(messages[index]);
                },
              ),
            ),

            //ESto es la parte inferior donde sale el texto de enviar
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onSubmitted: (_) => send(),
                      decoration: InputDecoration(
                        hintText: "Escribe un mensaje...",
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  CircleAvatar(
                    backgroundColor: const Color.fromARGB(255, 104, 122, 254),
                    child: IconButton(
                      icon: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: send,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
