import 'package:flutter/material.dart';
import 'package:app_de_chats/models/message_models.dart';
import 'package:app_de_chats/style/app_colors.dart';
import 'package:app_de_chats/style/app_typogr.dart';
import 'package:app_de_chats/widgets/chat_widgets.dart';
import 'package:app_de_chats/widgets/chat/chat.dart';
import 'package:app_de_chats/websocket_service.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with TickerProviderStateMixin {
  final WebSocketService ws = WebSocketService();
  final TextEditingController controller = TextEditingController();
  final TextEditingController roomController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<ChatMessage> messages = [];
  String? username;
  String chatId = "general";
  final List<AnimationController> _animControllers = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    username ??= ModalRoute.of(context)?.settings.arguments as String? ?? "Usuario";
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), _connectToRoom);
  }

  void _connectToRoom() {
    ws.connect(chatId, (data) {
      if (!mounted) return;

      final ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 280),
      );
      _animControllers.add(ctrl);
      setState(() => messages.add(ChatMessage.fromJson(data)));
      ctrl.forward();
      _scrollToBottom();
    });
    ws.addUser(username!, chatId);
  }

  void changeRoom() {
    if (roomController.text.trim().isEmpty) return;
    ws.disconnect();
    setState(() {
      chatId = roomController.text.trim();
      messages.clear();
      _animControllers.clear();
    });
    _connectToRoom();
    roomController.clear();
  }

  void send() {
    if (controller.text.trim().isEmpty || username == null) return;
    ws.sendMessage(username!, controller.text.trim(), chatId);
    controller.clear();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    ws.disconnect();
    controller.dispose();
    roomController.dispose();
    _scrollController.dispose();
    for (final c in _animControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chatBg,
      appBar: ChatAppBar(chatId: chatId, username: username),
      body: Column(
        children: [
          _buildRoomSelector(),
          Expanded(
            child: messages.isEmpty
                ? _buildEmptyState()
                : _buildMessageList(),
          ),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: messages.length,
      itemBuilder: (_, i) => ChatBubble(
        message: messages[i],
        isMe: messages[i].sender == username,
        animation: _animControllers[i],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.chat_bubble_outline_rounded,
              size: 48, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(
            "Sin mensajes aún. ¡Di hola!",
            style: AppTypography.mono(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.horizontal(left: Radius.circular(10)),
              border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
            ),
            child: Text(
              "#",
              style: AppTypography.mono(
                color: AppColors.accent,
                size: 16,
                weight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: roomController,
              onSubmitted: (_) => changeRoom(),
              style: AppTypography.mono(size: 13),
              decoration: InputDecoration(
                hintText: "nueva-sala",
                hintStyle: AppTypography.mono(color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.surface2,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                border: const OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.border)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: changeRoom,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [AppColors.accent, Color(0xFF7C4DFF)]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text("Unirse",
                  style: AppTypography.title(size: 12, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      color: AppColors.surface,
      child: Row(
        children: [
          Text("#$chatId",
              style: AppTypography.mono(size: 11, color: AppColors.accent)),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: controller,
                onSubmitted: (_) => send(),
                style: AppTypography.mono(size: 13.5),
                decoration: const InputDecoration(
                  hintText: "Escribe un mensaje...",
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: send,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [AppColors.accent, Color(0xFF7C4DFF)]),
                borderRadius: BorderRadius.circular(13),
              ),
              child:
                  const Icon(Icons.send_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}