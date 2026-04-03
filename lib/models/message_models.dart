class ChatMessage {
  final String sender;
  final String content;
  final String type;

  ChatMessage({required this.sender, required this.content, required this.type});

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      sender: json['sender'] ?? 'Sistema',
      content: json['content'] ?? 
              (json['type'] == 'JOIN' ? 'se unió a la sala' : 'salió de la sala'),
      type: json['type'] ?? 'CHAT',
    );
  }
}