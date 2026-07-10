// lib/services/websocket_service.dart
//
// Connects to the Node.js Socket.IO server.
// Emits ScanEvent objects via a broadcast stream.
// Auto-reconnects on disconnect.
//
// In production: swap the mock stream for a real
// web_socket_channel / socket_io_client connection.

import 'dart:async';
import 'dart:convert';
import '../features/attendance/domain/attendance_model.dart';

enum WSStatus { connecting, connected, disconnected, error }

class WebSocketService {
  // ── Singleton ──────────────────────────────────────────
  WebSocketService._internal();
  static final WebSocketService instance = WebSocketService._internal();

  // ── State ──────────────────────────────────────────────
  WSStatus _status = WSStatus.disconnected;
  WSStatus get status => _status;

  final _statusCtrl = StreamController<WSStatus>.broadcast();
  Stream<WSStatus> get statusStream => _statusCtrl.stream;

  final _scanCtrl = StreamController<ScanEvent>.broadcast();
  Stream<ScanEvent> get scanStream => _scanCtrl.stream;

  Timer?  _reconnectTimer;
  Timer?  _mockTimer;        // only used for mock/demo mode
  bool    _isMockMode = true;// set false when real WS is ready
  int     _mockEventIdx = 0;

  // ── Connect ────────────────────────────────────────────
  Future<void> connect(String serverUrl) async {
    if (_status == WSStatus.connected) return;

    _setStatus(WSStatus.connecting);

    if (_isMockMode) {
      // Simulate successful connection after 1 second
      await Future.delayed(const Duration(seconds: 1));
      _setStatus(WSStatus.connected);
      _startMockFeed();
      return;
    }

    // ── Real implementation (uncomment when backend ready) ──
    // try {
    //   _socket = io.io(serverUrl, <String, dynamic>{
    //     'transports':  ['websocket'],
    //     'autoConnect': false,
    //   });
    //
    //   _socket!.onConnect((_) {
    //     _setStatus(WSStatus.connected);
    //     _reconnectTimer?.cancel();
    //   });
    //
    //   _socket!.onDisconnect((_) {
    //     _setStatus(WSStatus.disconnected);
    //     _scheduleReconnect(serverUrl);
    //   });
    //
    //   _socket!.onError((_) => _setStatus(WSStatus.error));
    //
    //   _socket!.on('rfid_scan', (data) {
    //     final event = ScanEvent.fromJson(
    //       data is String ? json.decode(data) : Map<String,dynamic>.from(data),
    //     );
    //     _scanCtrl.add(event);
    //   });
    //
    //   _socket!.connect();
    // } catch (e) {
    //   _setStatus(WSStatus.error);
    //   _scheduleReconnect(serverUrl);
    // }
  }

  // ── Disconnect ─────────────────────────────────────────
  void disconnect() {
    _mockTimer?.cancel();
    _reconnectTimer?.cancel();
    _setStatus(WSStatus.disconnected);
    // _socket?.disconnect();
  }

  // ── Dispose ────────────────────────────────────────────
  void dispose() {
    disconnect();
    _statusCtrl.close();
    _scanCtrl.close();
  }

  // ── Private helpers ────────────────────────────────────
  void _setStatus(WSStatus s) {
    _status = s;
    _statusCtrl.add(s);
  }

  void _scheduleReconnect(String url) {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () => connect(url));
  }

  // Pushes mock scan events every 4–8 seconds for demo/UI dev
  void _startMockFeed() {
    final events = ScanEvent.mockLiveFeed;
    _mockTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_scanCtrl.isClosed) return;
      final event = events[_mockEventIdx % events.length];
      // Re-stamp time to "now" so UI shows fresh timestamps
      final fresh = ScanEvent(
        id:          '${DateTime.now().millisecondsSinceEpoch}',
        cardUid:     event.cardUid,
        scanType:    event.scanType,
        scannedAt:   DateTime.now(),
        gateName:    event.gateName,
        deviceId:    event.deviceId,
        studentId:   event.studentId,
        studentName: event.studentName,
        rollNumber:  event.rollNumber,
        className:   event.className,
      );
      _scanCtrl.add(fresh);
      _mockEventIdx++;
    });
  }
}
