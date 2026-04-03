import 'package:flutter/material.dart';
import 'package:app_de_chats/style/app_colors.dart';
import 'package:app_de_chats/style/app_typogr.dart';
import 'package:app_de_chats/models/message_models.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;
  final Animation<double> animation;

  const ChatBubble({
    super.key, 
    required this.message, 
    required this.isMe, 
    required this.animation
  });

  @override
  Widget build(BuildContext context) {
    final isSystem = message.type == 'JOIN' || message.type == 'LEAVE';

    if (isSystem) {
      return FadeTransition(
        opacity: animation,
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              "${message.sender} ${message.content}",
              style: AppTypography.mono(size: 11, color: AppColors.textMuted),
            ),
          ),
        ),
      );
    }

    return FadeTransition(
      opacity: animation,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        child: Row(
          mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe) _Avatar(sender: message.sender, isMe: false),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!isMe)
                    Text(message.sender, style: AppTypography.mono(size: 10, color: AppColors.accent)),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.ownBubble : AppColors.ownBubble,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(isMe ? 18 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 18),
                      ),
                      border: Border.all(color: isMe ? AppColors.accent.withOpacity(0.2) : AppColors.border),
                    ),
                    child: Text(
                      message.content,
                      style: AppTypography.mono(color: isMe ? AppColors.ownText : AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
            if (isMe) const SizedBox(width: 8),
            if (isMe) _Avatar(sender: message.sender, isMe: true),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String sender;
  final bool isMe;
  const _Avatar({required this.sender, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30, height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: isMe 
          ? [AppColors.accent, const Color(0xFF7C4DFF)] 
          : [AppColors.surface2, AppColors.border],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          sender[0].toUpperCase(),
          style: AppTypography.title(size: 12, color: isMe ? Colors.white : AppColors.textMuted)),
      ),
    );
  }
}