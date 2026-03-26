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

  List<String> messages = [];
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        
        ws.connect((message) {
          final data = jsonDecode(message);
          if (mounted) {
            setState(() {
              String sender = data['sender'] ?? 'Sistema';
              String content = data['content'] ??
                  (data['type'] == 'JOIN' ? 'se ha unido' : 'ha salido');
              messages.add("$sender: $content");
            });
            _scrollToBottom();
          }
        });

        if (username != null) ws.addUser(username!);
      });
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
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
    if (controller.text.isEmpty) return;
    ws.sendMessage(username!, controller.text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, 
      appBar: AppBar(
        title: Text("Chat: $username"),
        backgroundColor: const Color.fromARGB(255, 104, 122, 254),
        foregroundColor: Colors.white,
      ),
      drawer: const Menulateral(), 
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController, 
                padding: const EdgeInsets.all(10),
                itemCount: messages.length,
                itemBuilder: (_, index) => ListTile(title: Text(messages[index])),
              ),
            ),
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
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  CircleAvatar(
                    backgroundColor: const Color.fromARGB(255, 104, 122, 254),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 20),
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