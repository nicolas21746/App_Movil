import 'dart:convert';
import 'package:app_de_chats/services/api_config.dart';
import 'package:stomp_dart_client/stomp.dart';
import 'package:stomp_dart_client/stomp_config.dart';
import 'package:stomp_dart_client/stomp_frame.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;
  WebSocketService._internal();
  StompClient? stompClient;
  bool _isConnected = false;

  void connect(String chatId, Function(dynamic) onMessageReceived) {
    if (_isConnected) return; //Para evitar duplicacion

    stompClient = StompClient(
      config: StompConfig(
        url: ApiConfig.wsUrl,
        onConnect: (StompFrame frame) {
          print('Conectado a sala: $chatId');
          _isConnected = true;

          // SUSCRIPCIÓN A SALA
          stompClient?.subscribe(
            destination: '/topic/chat/$chatId',
            callback: (frame) {
              if (frame.body != null) {
                final data = jsonDecode(frame.body!);
                onMessageReceived(data);
              }
            },
          );
        },

        beforeConnect: () async {
          print('⏳ Conectando...');
          await Future.delayed(const Duration(milliseconds: 200));
        },

        onDisconnect: (_) {
          print('🔌 Desconectado');
          _isConnected = false;
        },

        heartbeatIncoming: const Duration(seconds: 10),
        heartbeatOutgoing: const Duration(seconds: 10),
      ),
    );

    stompClient?.activate();
  }

  // 🔥 MENSAJE A SALA
  void sendMessage(String sender, String message, String chatId) {
    if (!_isConnected || stompClient == null) return;

    stompClient!.send(
      destination: '/app/chat.sendMessage',
      body: jsonEncode({
        "sender": sender,
        "content": message,
        "chatId": chatId,
        "type": "CHAT",
      }),
    );
  }

  // 🔥 UNIRSE A SALA
  void addUser(String username, String chatId) {
    if (!_isConnected || stompClient == null) return;

    stompClient!.send(
      destination: '/app/chat.addUser',
      body: jsonEncode({"sender": username, "chatId": chatId, "type": "JOIN"}),
    );
  }

  void disconnect() {
    stompClient?.deactivate();
    _isConnected = false;
  }
}
