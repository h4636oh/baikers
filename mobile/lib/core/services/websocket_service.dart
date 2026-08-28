import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/app_config.dart';
import '../models/models.dart';

typedef WsMessageHandler = void Function(Map<String, dynamic> message);

class WebSocketService {
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  Timer? _reconnectTimer;
  String? _sessionId;
  String? _token;
  WsMessageHandler? _onMessage;
  bool _disposed = false;
  int _reconnectAttempt = 0;

  bool get isConnected => _channel != null;

  Future<void> connect({
    required String sessionId,
    required String token,
    required WsMessageHandler onMessage,
  }) async {
    _sessionId = sessionId;
    _token = token;
    _onMessage = onMessage;
    _disposed = false;
    await _connectInternal();
  }

  Future<void> _connectInternal() async {
    if (_disposed || _sessionId == null || _token == null) return;

    final uri = Uri.parse(
      '${AppConfig.wsBaseUrl}/ws/sessions/$_sessionId?token=$_token',
    );
    try {
      _channel = WebSocketChannel.connect(uri);
      _subscription = _channel!.stream.listen(
        (data) {
          final message = jsonDecode(data as String) as Map<String, dynamic>;
          _onMessage?.call(message);
        },
        onError: (_) => _scheduleReconnect(),
        onDone: () => _scheduleReconnect(),
        cancelOnError: true,
      );
      _reconnectAttempt = 0;
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    _subscription?.cancel();
    _channel = null;
    final delay = Duration(seconds: (1 << _reconnectAttempt.clamp(0, 5)));
    _reconnectAttempt++;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, _connectInternal);
  }

  void sendLocation({
    required double lat,
    required double lng,
    required double heading,
    required int ts,
  }) {
    _send({
      'type': 'location',
      'lat': lat,
      'lng': lng,
      'heading': heading,
      'ts': ts,
    });
  }

  void sendLocationBurst(List<Map<String, dynamic>> pings) {
    _send({'type': 'location_burst', 'pings': pings.take(50).toList()});
  }

  void sendPresence(String status) {
    _send({'type': 'presence', 'status': status});
  }

  void sendAlert({
    required String alertType,
    required String senderName,
  }) {
    _send({
      'type': 'alert',
      'alert_type': alertType,
      'sender_name': senderName,
      'priority': 1,
    });
  }

  void _send(Map<String, dynamic> data) {
    if (_channel == null) return;
    _channel!.sink.add(jsonEncode(data));
  }

  Future<void> disconnect() async {
    _disposed = true;
    _reconnectTimer?.cancel();
    await _subscription?.cancel();
    await _channel?.sink.close();
    _channel = null;
  }
}
