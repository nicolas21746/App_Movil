import 'package:flutter/material.dart';
import 'package:app_de_chats/style/app_colors.dart';
import 'package:app_de_chats/style/app_typogr.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String chatId;
  final String? username;

  const ChatAppBar({super.key, required this.chatId, this.username});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 0,
      leading: _buildLeadingIcon(),
      title: _buildTitle(),
      actions: [_buildUserStatus()],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }

  Widget _buildLeadingIcon() {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Center(
        child: Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.accent, Color(0xFF7C4DFF)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.tag, color: Colors.white, size: 18),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(chatId, style: AppTypography.title(size: 16)),
          Text("Chat en tiempo real", style: AppTypography.mono(size: 10, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _buildUserStatus() {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Row(
        children: [
          _AvatarCircle(username: username),
          const SizedBox(width: 8),
          _OnlineDot(),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);
}

class _AvatarCircle extends StatelessWidget {
  final String? username;
  const _AvatarCircle({this.username});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32, height: 32,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [AppColors.accent, Color(0xFF7C4DFF)]),
      ),
      child: Center(
        child: Text(
          (username ?? "?")[0].toUpperCase(),
          style: AppTypography.title(size: 13, color: Colors.white),
        ),
      ),
    );
  }
}

class _OnlineDot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8, height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.green,
        boxShadow: [BoxShadow(color: AppColors.green.withOpacity(0.6), blurRadius: 6)],
      ),
    );
  }
}