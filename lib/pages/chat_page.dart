import 'package:flutter/material.dart';
import 'package:app_de_chats/websocket_service.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── TEMA DE COLORES ──────────────────────────────────────────────
class _Colors {
  static const bg = Color(0xFF0E1117);
  static const surface = Color(0xFF161B25);
  static const surface2 = Color(0xFF1E2433);
  static const border = Color(0xFF252D3D);
  static const accent = Color(0xFF4F6EF7);
  static const accentSoft = Color(0xFF2A3875);
  static const ownBubble = Color(0xFF1A2660);
  static const ownText = Color(0xFFB8C4FF);
  static const otherBubble = Color(0xFF1E2433);
  static const textPrimary = Color(0xFFE2E8F5);
  static const textMuted = Color(0xFF5A6585);
  static const green = Color(0xFF22D3A5);
  static const inputBg = Color(0xFF161B25);
}

class ChatPage extends StatefulWidget {
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with TickerProviderStateMixin {
  final WebSocketService ws = WebSocketService();
  final TextEditingController controller = TextEditingController();
  final TextEditingController roomController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, String>> messages = [];
  String? username;
  String chatId = "general";

  // ── animación para mensajes nuevos
  final List<AnimationController> _animControllers = [];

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
    Future.delayed(const Duration(milliseconds: 300), _connectToRoom);
  }

  // ── CONECTAR A SALA ──────────────────────────────────────────────
  void _connectToRoom() {
    ws.connect(chatId, (data) {
      if (!mounted) return;

      final ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 280),
      );
      _animControllers.add(ctrl);

      setState(() {
        messages.add({
          "sender": data['sender'] ?? 'Sistema',
          "content":
              data['content'] ??
              (data['type'] == 'JOIN'
                  ? 'se unió a la sala'
                  : 'salió de la sala'),
          "type": data['type'] ?? 'CHAT',
        });
      });

      ctrl.forward();
      _scrollToBottom();
    });

    ws.addUser(username!, chatId);
  }

  // ── CAMBIAR SALA ─────────────────────────────────────────────────
  void changeRoom() {
    if (roomController.text.trim().isEmpty) return;
    ws.disconnect();

    setState(() {
      chatId = roomController.text.trim();
      messages.clear();
      _animControllers.clear();
    });

    Future.delayed(const Duration(milliseconds: 300), _connectToRoom);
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
    for (final c in _animControllers) c.dispose();
    super.dispose();
  }

  // ── WIDGETS ──────────────────────────────────────────────────────

  Widget _buildAvatar(String sender) {
    final isMe = sender == username;
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: isMe
              ? [_Colors.accent, const Color(0xFF7C4DFF)]
              : [_Colors.surface2, _Colors.border],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          sender[0].toUpperCase(),
          style: GoogleFonts.syne(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isMe ? Colors.white : _Colors.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildMessage(Map<String, String> msg, int index) {
    final isMe = msg["sender"] == username;
    final isSystem = msg["type"] == 'JOIN' || msg["type"] == 'LEAVE';

    // Obtener o crear AnimationController
    final AnimationController ctrl;
    if (index < _animControllers.length) {
      ctrl = _animControllers[index];
    } else {
      ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 280),
        value: 1.0, // ya completado (mensajes previos)
      );
      _animControllers.add(ctrl);
    }

    final fadeAnim = CurvedAnimation(parent: ctrl, curve: Curves.easeOut);
    final slideAnim = Tween<Offset>(
      begin: Offset(isMe ? 0.05 : -0.05, 0.05),
      end: Offset.zero,
    ).animate(fadeAnim);

    // ── Sistema JOIN/LEAVE
    if (isSystem) {
      return FadeTransition(
        opacity: fadeAnim,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _Colors.surface2,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _Colors.border),
                ),
                child: Text(
                  "${msg["sender"]} ${msg["content"]}",
                  style: GoogleFonts.dmMono(
                    fontSize: 11,
                    color: _Colors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ── Burbuja CHAT
    return FadeTransition(
      opacity: fadeAnim,
      child: SlideTransition(
        position: slideAnim,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
          child: Row(
            mainAxisAlignment: isMe
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isMe) ...[
                _buildAvatar(msg["sender"]!),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Column(
                  crossAxisAlignment: isMe
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    if (!isMe)
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 3),
                        child: Text(
                          msg["sender"]!,
                          style: GoogleFonts.dmMono(
                            fontSize: 10,
                            color: _Colors.accent,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isMe ? _Colors.ownBubble : _Colors.otherBubble,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(18),
                          topRight: const Radius.circular(18),
                          bottomLeft: Radius.circular(isMe ? 18 : 4),
                          bottomRight: Radius.circular(isMe ? 4 : 18),
                        ),
                        border: Border.all(
                          color: isMe
                              ? _Colors.accent.withOpacity(0.25)
                              : _Colors.border,
                        ),
                      ),
                      child: Text(
                        msg["content"]!,
                        style: GoogleFonts.dmMono(
                          fontSize: 13.5,
                          color: isMe ? _Colors.ownText : _Colors.textPrimary,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isMe) ...[
                const SizedBox(width: 8),
                _buildAvatar(msg["sender"]!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── ROOM SELECTOR ─────────────────────────────────────────────────
  Widget _buildRoomSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: _Colors.surface,
        border: Border(bottom: BorderSide(color: _Colors.border)),
      ),
      child: Row(
        children: [
          // Prefijo #
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: _Colors.surface2,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(10),
              ),
              border: Border.all(color: _Colors.border),
            ),
            child: Text(
              "#",
              style: GoogleFonts.dmMono(
                color: _Colors.accent,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // Input
          Expanded(
            child: TextField(
              controller: roomController,
              onSubmitted: (_) => changeRoom(),
              style: GoogleFonts.dmMono(
                color: _Colors.textPrimary,
                fontSize: 13,
              ),
              decoration: InputDecoration(
                hintText: "nueva-sala",
                hintStyle: GoogleFonts.dmMono(
                  color: _Colors.textMuted,
                  fontSize: 13,
                ),
                filled: true,
                fillColor: _Colors.surface2,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: _Colors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: _Colors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: _Colors.accent),
                ),
              ),
            ),
          ),
          // Botón Unirse
          GestureDetector(
            onTap: changeRoom,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_Colors.accent, Color(0xFF7C4DFF)],
                ),
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(10),
                ),
              ),
              child: Text(
                "Unirse",
                style: GoogleFonts.syne(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── MESSAGE INPUT ─────────────────────────────────────────────────
  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      decoration: BoxDecoration(
        color: _Colors.surface,
        border: Border(top: BorderSide(color: _Colors.border)),
      ),
      child: Row(
        children: [
          // Prefijo sala
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              "#$chatId",
              style: GoogleFonts.dmMono(fontSize: 11, color: _Colors.accent),
            ),
          ),
          // Input
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: _Colors.inputBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _Colors.border),
              ),
              child: TextField(
                controller: controller,
                onSubmitted: (_) => send(),
                style: GoogleFonts.dmMono(
                  color: _Colors.textPrimary,
                  fontSize: 13.5,
                ),
                decoration: InputDecoration(
                  hintText: "Escribe un mensaje...",
                  hintStyle: GoogleFonts.dmMono(
                    color: _Colors.textMuted,
                    fontSize: 13.5,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Botón enviar
          GestureDetector(
            onTap: send,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_Colors.accent, Color(0xFF7C4DFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── BUILD ─────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _Colors.bg,

      // ── AppBar
      appBar: AppBar(
        backgroundColor: _Colors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_Colors.accent, Color(0xFF7C4DFF)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.tag, color: Colors.white, size: 18),
          ),
        ),
        title: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                chatId,
                style: GoogleFonts.syne(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _Colors.textPrimary,
                ),
              ),
              Text(
                "Chat en tiempo real",
                style: GoogleFonts.dmMono(
                  fontSize: 10,
                  color: _Colors.textMuted,
                ),
              ),
            ],
          ),
        ),
        actions: [
          // Estado online
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                // Avatar usuario
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [_Colors.accent, Color(0xFF7C4DFF)],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      (username ?? "?")[0].toUpperCase(),
                      style: GoogleFonts.syne(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Dot online
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _Colors.green,
                    boxShadow: [
                      BoxShadow(
                        color: _Colors.green.withOpacity(0.6),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _Colors.border),
        ),
      ),

      body: Column(
        children: [
          // 🔥 ROOM SELECTOR
          _buildRoomSelector(),

          // 🔹 MENSAJES
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 48,
                          color: _Colors.textMuted.withOpacity(0.4),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Sin mensajes aún. ¡Di hola!",
                          style: GoogleFonts.dmMono(
                            color: _Colors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: messages.length,
                    itemBuilder: (_, i) => _buildMessage(messages[i], i),
                  ),
          ),

          // 🔹 INPUT
          _buildInput(),
        ],
      ),
    );
  }
}
