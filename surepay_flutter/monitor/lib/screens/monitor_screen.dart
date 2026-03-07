import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/traffic_entry.dart';
import '../server/terminal_server.dart';
import '../server/response_factory.dart';

class MonitorScreen extends StatefulWidget {
  const MonitorScreen({super.key});

  @override
  State<MonitorScreen> createState() => _MonitorScreenState();
}

class _MonitorScreenState extends State<MonitorScreen> with SingleTickerProviderStateMixin {
  final _server = TerminalServer();
  final _portController = TextEditingController(text: '7070');
  final _logs = <TrafficEntry>[];
  final _scrollController = ScrollController();

  bool _isRunning = false;
  bool _clientConnected = false;
  String? _clientAddr;
  PendingRequest? _pendingRequest;
  List<String> _deviceIps = [];

  // Editable response fields for manual mode
  Map<String, TextEditingController> _responseControllers = {};

  StreamSubscription? _trafficSub;
  StreamSubscription? _connectionSub;
  StreamSubscription? _pendingSub;

  TrafficEntry? _selectedEntry;

  late AnimationController _pulseController;

  final _timeFormat = DateFormat('HH:mm:ss.SSS');

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _trafficSub = _server.trafficStream.listen((entry) {
      setState(() {
        _logs.add(entry);
      });
      _scrollToBottom();
    });
    _connectionSub = _server.connectionStatusStream.listen((connected) {
      setState(() {
        _clientConnected = connected;
        _clientAddr = _server.clientAddress;
      });
    });
    _pendingSub = _server.pendingRequestStream.listen((req) {
      setState(() {
        _pendingRequest = req;
        _setupResponseControllers(req);
      });
    });

    _detectDeviceIps();
  }

  Future<void> _detectDeviceIps() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      final ips = <String>[];
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (!addr.isLoopback) {
            ips.add(addr.address);
          }
        }
      }
      if (mounted) setState(() => _deviceIps = ips);
    } catch (_) {
      // Fallback — couldn't detect IPs
    }
  }

  @override
  void dispose() {
    _trafficSub?.cancel();
    _connectionSub?.cancel();
    _pendingSub?.cancel();
    _server.dispose();
    _portController.dispose();
    _scrollController.dispose();
    _pulseController.dispose();
    for (final c in _responseControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _toggleServer() async {
    if (_isRunning) {
      await _server.stop();
      setState(() => _isRunning = false);
    } else {
      final port = int.tryParse(_portController.text) ?? 7070;
      try {
         await _detectDeviceIps();
        await _server.start(port: port,address: _deviceIps.first);
       
        setState(() => _isRunning = true);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to start: $e')),
          );
        }
      }
    }
  }

  void _setupResponseControllers(PendingRequest req) {
    for (final c in _responseControllers.values) {
      c.dispose();
    }

    Map<String, String> defaults;
    if (FunctionNames.transactionFunctions.contains(req.functionId)) {
      defaults = ResponseFactory.defaultTransactionFields(req.payload);
    } else if (FunctionNames.reconciliationFunctions.contains(req.functionId)) {
      defaults = ResponseFactory.defaultReconciliationFields();
    } else if (FunctionNames.terminalInfoFunctions.contains(req.functionId)) {
      defaults = ResponseFactory.defaultTerminalInfoFields();
    } else {
      defaults = {'response': '0'};
    }

    _responseControllers = {
      for (final e in defaults.entries) e.key: TextEditingController(text: e.value),
    };
  }

  void _sendManualResponse() {
    if (_pendingRequest == null) return;

    final req = _pendingRequest!;
    String responsePayload;

    if (FunctionNames.transactionFunctions.contains(req.functionId)) {
      responsePayload = ResponseFactory.buildCustomTransactionResponse(
        req.functionId,
        status: int.tryParse(_responseControllers['status']?.text ?? '0') ?? 0,
        maskedPan: _responseControllers['maskedPan']?.text ?? '',
        schemeName: _responseControllers['schemeName']?.text ?? '',
        dateTime: _responseControllers['dateTime']?.text ?? '',
        authCode: _responseControllers['authCode']?.text ?? '',
        responseCode: _responseControllers['responseCode']?.text ?? '',
        referenceNo: _responseControllers['referenceNo']?.text ?? '',
        merchantId: _responseControllers['merchantId']?.text ?? '',
        amount: _responseControllers['amount']?.text ?? '',
        terminalId: _responseControllers['terminalId']?.text ?? '',
      );
    } else if (FunctionNames.reconciliationFunctions.contains(req.functionId)) {
      responsePayload = ResponseFactory.buildCustomReconciliationResponse(
        req.functionId,
        status: int.tryParse(_responseControllers['status']?.text ?? '3') ?? 3,
        matchedCode: _responseControllers['matchedCode']?.text ?? '',
        matchedText: _responseControllers['matchedText']?.text ?? '',
      );
    } else if (FunctionNames.terminalInfoFunctions.contains(req.functionId)) {
      responsePayload = ResponseFactory.buildCustomTerminalInfoResponse(
        req.functionId,
        modelName: _responseControllers['modelName']?.text ?? '',
        terminalId: _responseControllers['terminalId']?.text ?? '',
        serialNumber: _responseControllers['serialNumber']?.text ?? '',
        simMnc: _responseControllers['simMnc']?.text ?? '',
      );
    } else {
      responsePayload = '${req.functionId}${_responseControllers['response']?.text ?? '0'}';
    }

    req.respond(responsePayload);
    setState(() => _pendingRequest = null);
  }

  void _sendAutoError(int errorCode) {
    if (_pendingRequest == null) return;
    _pendingRequest!.respond(ResponseFactory.buildErrorResponse(_pendingRequest!.functionId, errorCode));
    setState(() => _pendingRequest = null);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.monitor_heart_outlined, color: cs.primary, size: 22),
            const SizedBox(width: 10),
            const Text(
              'SurePay Terminal Monitor',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
            ),
          ],
        ),
        actions: [
          // Connection indicator
          AnimatedBuilder(
            animation: _pulseController,
            builder: (_, __) => Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _clientConnected
                    ? Color.lerp(
                        const Color(0xFF00E676),
                        const Color(0xFF69F0AE),
                        _pulseController.value,
                      )
                    : _isRunning
                        ? Color.lerp(
                            const Color(0xFFFFB300),
                            const Color(0xFFFFD54F),
                            _pulseController.value,
                          )
                        : Colors.grey.shade700,
                boxShadow: [
                  if (_clientConnected || _isRunning)
                    BoxShadow(
                      color: (_clientConnected ? const Color(0xFF00E676) : const Color(0xFFFFB300))
                          .withValues(alpha: 0.5 * _pulseController.value),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _clientConnected
                ? 'Connected'
                : _isRunning
                    ? 'Waiting...'
                    : 'Offline',
            style: TextStyle(
              color: _clientConnected
                  ? const Color(0xFF00E676)
                  : _isRunning
                      ? const Color(0xFFFFB300)
                      : Colors.grey,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: isWide ? _buildWideLayout(cs) : _buildNarrowLayout(cs),
    );
  }

  Widget _buildWideLayout(ColorScheme cs) {
    return Row(
      children: [
        // Left panel — server controls + response editor
        SizedBox(
          width: 340,
          child: Column(
            children: [
              _buildServerControls(cs),
              if (_pendingRequest != null) Expanded(child: _buildResponseEditor(cs)),
              if (_pendingRequest == null && _selectedEntry != null) Expanded(child: _buildDetailPanel(cs)),
            ],
          ),
        ),
        VerticalDivider(width: 1, color: cs.outlineVariant.withValues(alpha: 0.3)),
        // Right panel — traffic log
        Expanded(child: _buildTrafficLog(cs)),
      ],
    );
  }

  Widget _buildNarrowLayout(ColorScheme cs) {
    return Column(
      children: [
        _buildServerControls(cs),
        if (_pendingRequest != null) SizedBox(height: 250, child: _buildResponseEditor(cs)),
        Expanded(child: _buildTrafficLog(cs)),
      ],
    );
  }

  Widget _buildServerControls(ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        border: Border(
          bottom: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.2)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Port + Start/Stop
          Row(
            children: [
              SizedBox(
                width: 90,
                child: TextField(
                  controller: _portController,
                  enabled: !_isRunning,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
                  decoration: const InputDecoration(
                    labelText: 'Port',
                    prefixIcon: Icon(Icons.tag, size: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _toggleServer,
                  icon: Icon(
                    _isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded,
                    size: 20,
                  ),
                  label: Text(_isRunning ? 'Stop Server' : 'Start Server'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _isRunning ? const Color(0xFFCF6679) : const Color(0xFF00E676),
                    foregroundColor: _isRunning ? Colors.white : const Color(0xFF0A0E14),
                    minimumSize: const Size.fromHeight(44),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Server address display
          if (_isRunning && _deviceIps.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: cs.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.wifi, size: 14, color: cs.primary),
                      const SizedBox(width: 6),
                      Text(
                        'Connect to:',
                        style: TextStyle(fontSize: 11, color: cs.onSurface.withValues(alpha: 0.6)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ..._deviceIps.map((ip) => Padding(
                        padding: const EdgeInsets.only(left: 20),
                        child: SelectableText(
                          '$ip:${_portController.text}',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: cs.primary,
                          ),
                        ),
                      )),
                ],
              ),
            ),
          // Client info
          if (_clientConnected && _clientAddr != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF00E676).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: const Color(0xFF00E676).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.devices, size: 14, color: Color(0xFF00E676)),
                  const SizedBox(width: 8),
                  Text(
                    'Client: $_clientAddr',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Color(0xFF00E676),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          // Response mode
          Row(
            children: [
              const Text('Mode:', style: TextStyle(fontSize: 13)),
              const SizedBox(width: 8),
              Expanded(
                child: SegmentedButton<ResponseMode>(
                  selected: {_server.responseMode},
                  onSelectionChanged: (s) {
                    setState(() => _server.responseMode = s.first);
                  },
                  segments: const [
                    ButtonSegment(
                      value: ResponseMode.auto,
                      icon: Icon(Icons.flash_on, size: 16),
                      label: Text('Auto', style: TextStyle(fontSize: 12)),
                    ),
                    ButtonSegment(
                      value: ResponseMode.manual,
                      icon: Icon(Icons.edit_note, size: 16),
                      label: Text('Manual', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrafficLog(ColorScheme cs) {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0D1117),
            border: Border(
              bottom: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.2)),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.list_alt, size: 16, color: cs.primary),
              const SizedBox(width: 8),
              Text(
                'Traffic Log (${_logs.length})',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18),
                onPressed: () => setState(() {
                  _logs.clear();
                  _selectedEntry = null;
                }),
                tooltip: 'Clear log',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
        Expanded(
          child: _logs.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.wifi_tethering, size: 48, color: cs.onSurface.withValues(alpha: 0.2)),
                      const SizedBox(height: 12),
                      Text(
                        _isRunning ? 'Waiting for requests...' : 'Start the server to begin',
                        style: TextStyle(color: cs.onSurface.withValues(alpha: 0.4)),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: _logs.length,
                  itemBuilder: (_, i) => _buildTrafficItem(_logs[i], i, cs),
                ),
        ),
      ],
    );
  }

  Widget _buildTrafficItem(TrafficEntry entry, int index, ColorScheme cs) {
    final isRequest = entry.direction == TrafficDirection.request;
    final isSystem = entry.functionId == '----';

    Color arrowColor;
    IconData icon;

    if (isSystem) {
      arrowColor = const Color(0xFF64B5F6);
      icon = Icons.info_outline;
    } else if (isRequest) {
      arrowColor = const Color(0xFF00E5FF);
      icon = Icons.arrow_forward;
    } else if (entry.isError) {
      arrowColor = const Color(0xFFCF6679);
      icon = Icons.arrow_back;
    } else {
      arrowColor = const Color(0xFF00E676);
      icon = Icons.arrow_back;
    }

    final isSelected = _selectedEntry == entry;

    return InkWell(
      onTap: isSystem ? null : () => setState(() => _selectedEntry = isSelected ? null : entry),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? cs.primary.withValues(alpha: 0.08)
              : index.isEven
                  ? Colors.transparent
                  : Colors.white.withValues(alpha: 0.02),
          border: isSelected ? Border(left: BorderSide(color: cs.primary, width: 3)) : null,
        ),
        child: Row(
          children: [
            // Timestamp
            SizedBox(
              width: 80,
              child: Text(
                _timeFormat.format(entry.timestamp),
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ),
            // Direction indicator
            Container(
              width: 54,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: arrowColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 12, color: arrowColor),
                  const SizedBox(width: 2),
                  Text(
                    isSystem ? 'SYS' : (isRequest ? 'REQ' : 'RES'),
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      color: arrowColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Function ID badge
            if (!isSystem)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  entry.functionId,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: cs.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(width: 8),
            // Function name + payload
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.functionName,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: cs.onSurface,
                    ),
                  ),
                  if (entry.fields.isNotEmpty)
                    Text(
                      entry.fields.entries.map((e) => '${e.key}: ${e.value}').join(' · '),
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: cs.onSurface.withValues(alpha: 0.5),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (entry.fields.isEmpty && entry.decodedPayload.isNotEmpty && !isSystem)
                    Text(
                      entry.decodedPayload,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: cs.onSurface.withValues(alpha: 0.5),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (isSystem && entry.decodedPayload.isNotEmpty)
                    Text(
                      entry.decodedPayload,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailPanel(ColorScheme cs) {
    final entry = _selectedEntry!;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        border: Border(
          top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.2)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: cs.primary),
                const SizedBox(width: 8),
                const Text('Detail', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, size: 16),
                  onPressed: () => setState(() => _selectedEntry = null),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _detailRow('Direction', entry.direction == TrafficDirection.request ? 'Request' : 'Response'),
                  _detailRow('Function', '${entry.functionId} — ${entry.functionName}'),
                  _detailRow('Time', _timeFormat.format(entry.timestamp)),
                  if (entry.fields.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Text('Fields', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                    const SizedBox(height: 4),
                    ...entry.fields.entries.map(
                      (e) => _detailRow(e.key, e.value),
                    ),
                  ],
                  const SizedBox(height: 8),
                  const Text('Raw Hex', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A2230),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: SelectableText(
                      entry.rawHex.isEmpty ? '(none)' : entry.rawHex,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Decoded Payload', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A2230),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: SelectableText(
                      entry.decodedPayload.isEmpty ? '(empty)' : entry.decodedPayload,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponseEditor(ColorScheme cs) {
    final req = _pendingRequest!;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        border: Border(
          top: BorderSide(color: const Color(0xFFFFB300).withValues(alpha: 0.4)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            color: const Color(0xFFFFB300).withValues(alpha: 0.08),
            child: Row(
              children: [
                const Icon(Icons.edit_note, size: 18, color: Color(0xFFFFB300)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pending: ${req.functionName}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Color(0xFFFFB300),
                        ),
                      ),
                      if (req.decodedFields.isNotEmpty)
                        Text(
                          req.decodedFields.entries.map((e) => '${e.key}: ${e.value}').join(' · '),
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withValues(alpha: 0.5),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Fields
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                children: _responseControllers.entries.map((e) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: TextField(
                      controller: e.value,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                      decoration: InputDecoration(
                        labelText: _prettyFieldName(e.key),
                        labelStyle: const TextStyle(fontSize: 12),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _sendAutoError(-55),
                    icon: const Icon(Icons.error_outline, size: 16),
                    label: const Text('Send Error', style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFCF6679),
                      side: const BorderSide(color: Color(0xFFCF6679)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: _sendManualResponse,
                    icon: const Icon(Icons.send, size: 16),
                    label: const Text('Send Response', style: TextStyle(fontSize: 12)),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF00E676),
                      foregroundColor: const Color(0xFF0A0E14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _prettyFieldName(String key) {
    // Convert camelCase to Title Case
    final result = key.replaceAllMapped(
      RegExp(r'[A-Z]'),
      (m) => ' ${m.group(0)}',
    );
    return result[0].toUpperCase() + result.substring(1);
  }
}
