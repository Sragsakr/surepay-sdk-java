import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'surepay_constants.dart';
import 'surepay_response_parser.dart';

/// Low-level TCP socket wrapper for SUREPAY protocol.
/// Manages connection lifecycle, send/receive, and timeouts.
class SurePayTcpClient {
  final String host;
  final int port;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  Socket? _socket;
  bool _isConnected = false;

  // Completer for awaiting the next response frame
  Completer<List<int>>? _pendingResponse;
  final List<int> _buffer = [];

  SurePayTcpClient({
    required this.host,
    this.port = SurePayConstants.defaultPort,
    this.connectTimeout = const Duration(milliseconds: SurePayConstants.connectionTimeoutMs),
    this.receiveTimeout = const Duration(milliseconds: SurePayConstants.receiveTimeoutMs),
  });

  bool get isConnected => _isConnected;

  /// Open TCP connection to the terminal.
  Future<void> connect() async {
    if (_isConnected) return;
    try {
      _socket = await Socket.connect(host, port, timeout: connectTimeout);
      _isConnected = true;
      _buffer.clear();
      _socket!.listen(
        _onData,
        onError: _onError,
        onDone: _onDone,
        cancelOnError: false,
      );
    } on SocketException catch (e) {
      _isConnected = false;
      throw SurePayConnectionException('Cannot connect to $host:$port — ${e.message}');
    }
  }

  /// Close TCP connection gracefully.
  Future<void> disconnect() async {
    _isConnected = false;
    await _socket?.close();
    _socket = null;
    _buffer.clear();
    _pendingResponse?.completeError(
      SurePayConnectionException('Connection closed'),
    );
    _pendingResponse = null;
  }

  /// Send a raw request and await response frame.
  Future<List<int>> sendAndReceive(Uint8List request) async {
    if (!_isConnected || _socket == null) {
      throw SurePayConnectionException('Not connected');
    }
    if (_pendingResponse != null) {
      throw StateError('Another request is still pending');
    }

    _pendingResponse = Completer<List<int>>();
    _buffer.clear();

    try {
      _socket!.add(request);
      await _socket!.flush();

      return await _pendingResponse!.future.timeout(
        receiveTimeout,
        onTimeout: () {
          _pendingResponse = null;
          throw SurePayTimeoutException(
            'No response from terminal within ${receiveTimeout.inSeconds}s',
          );
        },
      );
    } catch (e) {
      _pendingResponse = null;
      rethrow;
    }
  }

  void _onData(Uint8List data) {
    _buffer.addAll(data);

    // Look for a complete STX...ETX frame
    final start = _buffer.indexOf(SurePayConstants.stx);
    if (start == -1) return;

    final end = _buffer.indexOf(SurePayConstants.etx, start + 1);
    if (end == -1) return;

    final frame = List<int>.from(_buffer.sublist(start, end + 1));
    _buffer.clear();

    if (_pendingResponse != null && !_pendingResponse!.isCompleted) {
      _pendingResponse!.complete(frame);
      _pendingResponse = null;
    }
  }

  void _onError(Object error) {
    _isConnected = false;
    _pendingResponse?.completeError(
      SurePayConnectionException('Socket error: $error'),
    );
    _pendingResponse = null;
  }

  void _onDone() {
    _isConnected = false;
    _pendingResponse?.completeError(
      SurePayConnectionException('Connection closed by terminal'),
    );
    _pendingResponse = null;
  }
}

// ─── Exceptions ──────────────────────────────────────────────────────────────

class SurePayConnectionException implements Exception {
  final String message;
  const SurePayConnectionException(this.message);
  @override
  String toString() => 'SurePayConnectionException: $message';
}

class SurePayTimeoutException implements Exception {
  final String message;
  const SurePayTimeoutException(this.message);
  @override
  String toString() => 'SurePayTimeoutException: $message';
}
