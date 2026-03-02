import 'dart:async';

import 'package:surepay_sdk/surepay_sdk.dart';

/// Test double for [Transport]. Records calls and returns configurable responses
/// so client/connection tests run without a real Socket.
class FakeTransport extends Transport {
  bool _connected = false;
  String? _nextResponse;
  Object? _nextError;
  final List<List<int>> sentFrames = [];

  @override
  bool get isConnected => _connected;

  /// Set the next response to return from [sendAndReceive].
  void setNextResponse(String payload) {
    _nextResponse = payload;
    _nextError = null;
  }

  /// Set the next error to throw from [sendAndReceive].
  void setNextError(Object error) {
    _nextError = error;
    _nextResponse = null;
  }

  @override
  Future<void> connect(String host, int port, Duration timeout) async {
    await close();
    _connected = true;
  }

  @override
  Future<String> sendAndReceive(List<int> frameBytes, Duration timeout) async {
    if (!_connected) {
      throw const SurePayIntegrationError(-1000, 'COM port not opened');
    }
    sentFrames.add(List.from(frameBytes));
    if (_nextError != null) {
      final err = _nextError!;
      _nextError = null;
      throw err;
    }
    // Build STX + body + ETX so client's FrameParser.extractPayload works
    const stx = 0x02;
    const etx = 0x03;
    final body = _nextResponse ?? '00010'; // 0001 + '0' = checkConnection success
    _nextResponse = null;
    return '${String.fromCharCode(stx)}$body${String.fromCharCode(etx)}';
  }

  @override
  Future<void> close() async {
    _connected = false;
  }
}
