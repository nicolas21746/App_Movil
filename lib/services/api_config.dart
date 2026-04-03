class ApiConfig {
  // Cambia esto una sola vez y modificas el HTTP y WebSockets
  //static const String baseUrl = "http://10.0.2.2:8080";
  //"http://10.0.2.2:3000"; //para Mockoon
  
  static const String ip = "10.0.2.2"; 
  
  // URLs para HTTP
  static const String baseUrl = "http://$ip:8080"; // O :3000 para Mockoon
  
  // URL para WebSockets (STOMP suele usar /ws)
  static const String wsUrl = "ws://$ip:8080/ws";
}