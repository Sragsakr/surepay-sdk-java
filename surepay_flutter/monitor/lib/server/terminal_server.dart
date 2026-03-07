import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/traffic_entry.dart';
import 'request_decoder.dart';
import 'response_factory.dart';

/// Response mode — auto sends instant success, manual waits for user.
enum ResponseMode { auto, manual }

/// Event emitted when a request arrives and is waiting for a manual response.
class PendingRequest {
  final String functionId;
  final String functionName;
  final String payload;
  final Map<String, String> decodedFields;
  final Completer<String> _responseCompleter;

  PendingRequest({
    required this.functionId,
    required this.functionName,
    required this.payload,
    required this.decodedFields,
    required Completer<String> responseCompleter,
  }) : _responseCompleter = responseCompleter;

  /// Send a response back to the client.
  void respond(String responsePayload) {
    if (!_responseCompleter.isCompleted) {
      _responseCompleter.complete(responsePayload);
    }
  }
}

/// TCP server that simulates a SurePay POS terminal.
class TerminalServer {
  ServerSocket? _server;
  Socket? _clientSocket;
  StreamSubscription? _clientSubscription;

  final _trafficController = StreamController<TrafficEntry>.broadcast();
  final _pendingRequestController = StreamController<PendingRequest>.broadcast();
  final _connectionStatusController = StreamController<bool>.broadcast();

  /// Stream of traffic entries (requests and responses).
  Stream<TrafficEntry> get trafficStream => _trafficController.stream;

  /// Stream of pending requests (manual mode only).
  Stream<PendingRequest> get pendingRequestStream => _pendingRequestController.stream;

  /// Stream of connection status changes (true = client connected).
  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;

  ResponseMode responseMode = ResponseMode.auto;

  bool get isRunning => _server != null;
  bool get hasClient => _clientSocket != null;
  String? get clientAddress {
    try {
      return _clientSocket?.remoteAddress.address;
    } catch (_) {
      return null;
    }
  }

  /// Start the TCP server on [port].
  Future<void> start({String address = '0.0.0.0', int port = 7070}) async {
    await stop();
    _server = await ServerSocket.bind(address, port);
    print("Server started on $address:$port");
    _server!.listen(_onClientConnect);
  }

  /// Stop the server and disconnect any client.
  Future<void> stop() async {
    await _clientSubscription?.cancel();
    _clientSubscription = null;
    _clientSocket?.destroy();
    _clientSocket = null;
    await _server?.close();
    _server = null;
    _connectionStatusController.add(false);
  }

  void _onClientConnect(Socket socket) {
    // Only one client at a time — disconnect previous if any.
    _clientSubscription?.cancel();
    _clientSocket?.destroy();
    _clientSocket = socket;
    _connectionStatusController.add(true);

    _addLog(TrafficEntry(
      timestamp: DateTime.now(),
      direction: TrafficDirection.response,
      functionId: '----',
      functionName: 'Client Connected',
      rawHex: '',
      decodedPayload: 'From ${socket.remoteAddress.address}:${socket.remotePort}',
    ));

    final buffer = <int>[];

    _clientSubscription = socket.listen(
      (data) {
        buffer.addAll(data);
        // Check for ETX (0x03) — end of frame
        while (buffer.contains(0x03)) {
          final etxIndex = buffer.indexOf(0x03);
          final frame = buffer.sublist(0, etxIndex + 1);
          buffer.removeRange(0, etxIndex + 1);
          _handleFrame(frame);
        }
      },
      onError: (_) => _onClientDisconnect(),
      onDone: _onClientDisconnect,
      cancelOnError: false,
    );
  }

  void _onClientDisconnect() {
    _addLog(TrafficEntry(
      timestamp: DateTime.now(),
      direction: TrafficDirection.response,
      functionId: '----',
      functionName: 'Client Disconnected',
      rawHex: '',
      decodedPayload: '',
    ));
    _clientSocket = null;
    _clientSubscription = null;
    _connectionStatusController.add(false);
  }

  Future<void> _handleFrame(List<int> frame) async {
    final rawHex = frame.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join(' ');

    // Strip STX and ETX
    if (frame.isEmpty || frame.first != 0x02 || frame.last != 0x03) {
      _addLog(TrafficEntry(
        timestamp: DateTime.now(),
        direction: TrafficDirection.request,
        functionId: '????',
        functionName: 'Invalid Frame',
        rawHex: rawHex,
        decodedPayload: 'Missing STX/ETX',
        isError: true,
      ));
      return;
    }

    final bodyBytes = frame.sublist(1, frame.length - 1);
    final body = utf8.decode(bodyBytes);

    if (body.length < 4) {
      _addLog(TrafficEntry(
        timestamp: DateTime.now(),
        direction: TrafficDirection.request,
        functionId: '????',
        functionName: 'Invalid Frame',
        rawHex: rawHex,
        decodedPayload: 'Body too short: $body',
        isError: true,
      ));
      return;
    }

    final functionId = body.substring(0, 4);
    final payload = body.length > 4 ? body.substring(4) : '';
    final functionName = FunctionNames.nameFor(functionId);
    final decodedFields = RequestDecoder.decode(functionId, payload);

    // Log the request
    _addLog(TrafficEntry(
      timestamp: DateTime.now(),
      direction: TrafficDirection.request,
      functionId: functionId,
      functionName: functionName,
      rawHex: rawHex,
      decodedPayload: payload,
      fields: decodedFields,
    ));

    // Generate or wait for response
    String responsePayload;
    if (responseMode == ResponseMode.auto) {
      responsePayload = ResponseFactory.buildAutoResponse(functionId, payload);
    } else {
      final completer = Completer<String>();
      _pendingRequestController.add(PendingRequest(
        functionId: functionId,
        functionName: functionName,
        payload: payload,
        decodedFields: decodedFields,
        responseCompleter: completer,
      ));
      responsePayload = await completer.future;
    }

    // Build response frame
    final responseBody = utf8.encode(responsePayload);
    final responseFrame = [0x02, ...responseBody, 0x03];
    final responseHex = responseFrame.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join(' ');

    // Strip functionId for display
    final displayPayload = responsePayload.length > 4 ? responsePayload.substring(4) : responsePayload;

    _addLog(TrafficEntry(
      timestamp: DateTime.now(),
      direction: TrafficDirection.response,
      functionId: functionId,
      functionName: functionName,
      rawHex: responseHex,
      decodedPayload: displayPayload,
    ));

    // Send response
    try {
      _clientSocket?.add(responseFrame);
      await _clientSocket?.flush();
    } catch (_) {
      // Client may have disconnected
    }
  }

  void _addLog(TrafficEntry entry) {
    _trafficController.add(entry);
  }

  void dispose() {
    stop();
    _trafficController.close();
    _pendingRequestController.close();
    _connectionStatusController.close();
  }
}
