import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../protocol/frame.dart';
import '../models/surepay_error.dart';
import '../logging/verbose_logger.dart';

/// Abstract transport for TCP communication (allows test doubles).
abstract class Transport {
  bool get isConnected;
  Future<void> connect(String host, int port, Duration timeout);
  Future<String> sendAndReceive(List<int> frameBytes, Duration timeout);
  Future<void> close();
}

/// Default socket-based implementation.
class SocketTransport extends Transport {
  Socket? _socket;
  final VerboseLogger _logger;

  SocketTransport(this._logger);

  @override
  bool get isConnected => _socket != null;

  @override
  Future<void> connect(String host, int port, Duration timeout) async {
    await close();
    try {
      _socket = await Socket.connect(host, port, timeout: timeout);
    } catch (e) {
      throw const SurePayIntegrationError(-1000, 'COM port not opened');
    }
  }

  @override
  Future<String> sendAndReceive(List<int> frameBytes, Duration timeout) async {
    final socket = _socket;
    if (socket == null) {
      throw const SurePayIntegrationError(-1000, 'COM port not opened');
    }

    try {
      _logger.logResponse(utf8.decode(frameBytes));
      socket.add(frameBytes);
      await socket.flush();
    } catch (e) {
      await close();
      throw const SurePayIntegrationError(-1001, 'Failed to send data');
    }

    final completer = Completer<String>();
    final buffer = <int>[];
    Timer? timeoutTimer;
    StreamSubscription<List<int>>? subscription;

    void cleanup() {
      timeoutTimer?.cancel();
      subscription?.cancel();
    }

    timeoutTimer = Timer(timeout, () {
      if (!completer.isCompleted) {
        cleanup();
        completer.completeError(const SurePayIntegrationError(-1002, 'Failed to receive data'));
      }
    });

    subscription = socket.listen(
      (data) {
        buffer.addAll(data);
        if (buffer.contains(etx)) {
          if (!completer.isCompleted) {
            cleanup();
            final endIndex = buffer.indexOf(etx) + 1;
            final responseBytes = buffer.sublist(0, endIndex);
            completer.complete(utf8.decode(responseBytes));
          }
        }
      },
      onError: (e) {
        if (!completer.isCompleted) {
          cleanup();
          completer.completeError(const SurePayIntegrationError(-1002, 'Failed to receive data'));
        }
      },
      onDone: () {
        if (!completer.isCompleted) {
          cleanup();
          completer.completeError(const SurePayIntegrationError(-1002, 'Failed to receive data'));
        }
      },
      cancelOnError: true,
    );

    try {
      final result = await completer.future;
      _logger.logResponse(result);
      return result;
    } catch (e) {
      await close();
      rethrow;
    }
  }

  @override
  Future<void> close() async {
    if (_socket != null) {
      _socket!.destroy();
      _socket = null;
    }
  }
}
