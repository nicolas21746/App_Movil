import 'package:stomp_dart_client/stomp.dart';
import 'package:stomp_dart_client/stomp_config.dart';
import 'package:stomp_dart_client/stomp_frame.dart';

class WebSocketService {
  late StompClient stompClient;

  void connect(Function(dynamic) onMessageReceived) {
    stompClient = StompClient(
      config: StompConfig.SockJS(
        url: 'http://10.0.2.2:8080/ws', // 👈 tu endpoint
        onConnect: (StompFrame frame) {
          print('Conectado al WebSocket');

          stompClient.subscribe(
            destination: '/topic/public',
            callback: (frame) {
              if (frame.body != null) {
                onMessageReceived(frame.body);
              }
            },
          );
        },
        onWebSocketError: (error) => print(error),
      ),
    );

    stompClient.activate();
  }

  void sendMessage(String sender, String message) {
    stompClient.send(
      destination: '/app/sendMessage',
      body:
          '''
      {
        "sender": "$sender",
        "content": "$message",
        "type": "CHAT"
      }
      ''',
    );
  }

  void addUser(String username) {
    stompClient.send(
      destination: '/app/addUser',
      body:
          '''
      {
        "sender": "$username",
        "type": "JOIN"
      }
      ''',
    );
  }

  void disconnect() {
    stompClient.deactivate();
  }
}
