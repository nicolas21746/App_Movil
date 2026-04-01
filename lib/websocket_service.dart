import 'dart:convert';
import 'package:stomp_dart_client/stomp.dart';
import 'package:stomp_dart_client/stomp_config.dart';
import 'package:stomp_dart_client/stomp_frame.dart';

class WebSocketService {
  StompClient? stompClient;
  bool _isConnected = false;

  void connect(Function(dynamic) onMessageReceived) {
    stompClient = StompClient(
      config: StompConfig(
        url: 'ws://10.0.2.2:8080/ws', // ✅ SIN sockJS

        onConnect: (StompFrame frame) {
          print('✅ Conectado al WebSocket');
          _isConnected = true;

          stompClient?.subscribe(
            destination: '/topic/public',
            callback: (frame) {
              if (frame.body != null) {
                try {
                  final data = jsonDecode(frame.body!);
                  onMessageReceived(data);
                } catch (e) {
                  print("❌ Error parseando mensaje: $e");
                }
              }
            },
          );
        },

        beforeConnect: () async {
          print('⏳ Conectando...');
          await Future.delayed(const Duration(milliseconds: 200));
        },

        onWebSocketError: (error) {
          print('❌ Error WebSocket: $error');
        },

        onDisconnect: (frame) {
          print('🔌 Desconectado');
          _isConnected = false;
        },

        heartbeatIncoming: const Duration(seconds: 10),
        heartbeatOutgoing: const Duration(seconds: 10),
      ),
    );

    stompClient?.activate();
  }

  void sendMessage(String sender, String message) {
    if (!_isConnected || stompClient == null) {
      print("⚠️ No conectado aún");
      return;
    }

    stompClient!.send(
      destination: '/app/sendMessage',
      body: jsonEncode({"sender": sender, "content": message, "type": "CHAT"}),
    );
  }

  void addUser(String username) {
    if (!_isConnected || stompClient == null) {
      print("⚠️ No conectado aún");
      return;
    }

    stompClient!.send(
      destination: '/app/addUser',
      body: jsonEncode({"sender": username, "type": "JOIN"}),
    );
  }

  void disconnect() {
    stompClient?.deactivate();
    _isConnected = false;
  }
}
