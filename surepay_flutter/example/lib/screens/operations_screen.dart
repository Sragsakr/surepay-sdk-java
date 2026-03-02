import 'package:flutter/material.dart';
import 'package:surepay_sdk/surepay_sdk.dart';

class OperationsScreen extends StatefulWidget {
  final SurePayClient client;
  final String host;
  final int port;

  const OperationsScreen({
    super.key,
    required this.client,
    required this.host,
    required this.port,
  });

  @override
  State<OperationsScreen> createState() => _OperationsScreenState();
}

class _OperationsScreenState extends State<OperationsScreen> {
  bool _loading = false;
  String _resultText = '';
  bool _resultIsError = false;

  final _amountCtrl = TextEditingController();
  final _clientRefCtrl = TextEditingController();
  final _referenceNoCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _authCodeCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  final _scrollController = ScrollController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    _clientRefCtrl.dispose();
    _referenceNoCtrl.dispose();
    _dateCtrl.dispose();
    _authCodeCtrl.dispose();
    _passwordCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _run(String label, Future<void> Function() action) async {
    setState(() {
      _loading = true;
      _resultText = '';
      _resultIsError = false;
    });
    try {
      await action();
    } on SurePayError catch (e) {
      _showResult('$label Error\nCode: ${e.code}\n${e.message ?? ''}', isError: true);
    } catch (e) {
      _showResult('$label Error\n$e', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showResult(String text, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      _resultText = text;
      _resultIsError = isError;
    });
  }

  void _showTransactionResult(String label, TransactionResult result) {
    switch (result) {
      case TransactionSuccess(:final response):
        _showResult(
          '$label — Success\n'
          'Status: ${response.status}\n'
          'Amount: ${response.amount}\n'
          'Card: ${response.maskedPan}\n'
          'Scheme: ${response.schemeName}\n'
          'Auth Code: ${response.authCode}\n'
          'Response Code: ${response.responseCode}\n'
          'Reference: ${response.referenceNo}\n'
          'Date/Time: ${response.dateTime}\n'
          'Merchant ID: ${response.merchantId}\n'
          'Terminal ID: ${response.terminalId}',
        );
      case TransactionFailure(:final error):
        _showResult(
          '$label — Failed\nCode: ${error.code}\n${error.message ?? ''}',
          isError: true,
        );
    }
  }

  void _showReconciliationResult(ReconciliationResult result) {
    switch (result) {
      case ReconciliationSuccess(:final status, :final matchedCode, :final matchedText):
        _showResult(
          'Reconciliation — Success\n'
          'Status: $status\n'
          'Code: $matchedCode\n'
          'Text: $matchedText',
        );
      case ReconciliationFailure(:final error):
        _showResult(
          'Reconciliation — Failed\nCode: ${error.code}\n${error.message ?? ''}',
          isError: true,
        );
    }
  }

  // ─── Connection ───

  Future<void> _checkConnection() => _run('Check Connection', () async {
        final result = await widget.client.checkConnection();
        switch (result) {
          case CheckConnectionSuccess():
            _showResult('Check Connection — Success\nTerminal is reachable.');
          case CheckConnectionFailure(:final error):
            _showResult(
              'Check Connection — Failed\nCode: ${error.code}\n${error.message ?? ''}',
              isError: true,
            );
        }
      });

  Future<void> _reinitialize() => _run('Reinitialize', () async {
        await widget.client.reinitialize();
        _showResult('Reinitialize — Success\nTerminal reinitialized and reconnected.');
      });

  Future<void> _disconnect() => _run('Disconnect', () async {
        await widget.client.disconnect();
        _showResult('Disconnected from terminal.');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Disconnected')),
          );
          Navigator.of(context).pop();
        }
      });

  // ─── Purchase ───

  Future<void> _purchase() => _run('Purchase', () async {
        final result = await widget.client.performPurchase(_amountCtrl.text.trim());
        _showTransactionResult('Purchase', result);
      });

  Future<void> _purchaseWithClientRef() => _run('Purchase + Client Ref', () async {
        final result = await widget.client.performPurchaseWithClientReference(
          _amountCtrl.text.trim(),
          _clientRefCtrl.text.trim(),
        );
        _showTransactionResult('Purchase + Client Ref', result);
      });

  // ─── Transaction History ───

  Future<void> _getLastTransaction() => _run('Last Transaction', () async {
        final result = await widget.client.getLastTransaction();
        _showTransactionResult('Last Transaction', result);
      });

  Future<void> _reversal() => _run('Reversal', () async {
        final result = await widget.client.performReversal();
        _showTransactionResult('Reversal', result);
      });

  // ─── Refund ───

  Future<void> _refund() => _run('Refund', () async {
        final result = await widget.client.performRefund(
          amount: _amountCtrl.text.trim(),
          referenceNo: _referenceNoCtrl.text.trim(),
          date: _dateCtrl.text.trim(),
        );
        _showTransactionResult('Refund', result);
      });

  Future<void> _refundWithClientRef() => _run('Refund + Client Ref', () async {
        final result = await widget.client.performRefundWithClientReference(
          amount: _amountCtrl.text.trim(),
          referenceNo: _referenceNoCtrl.text.trim(),
          date: _dateCtrl.text.trim(),
          clientReference: _clientRefCtrl.text.trim(),
        );
        _showTransactionResult('Refund + Client Ref', result);
      });

  Future<void> _refundWithPassword() => _run('Refund + Password', () async {
        final result = await widget.client.performRefundWithPassword(
          amount: _amountCtrl.text.trim(),
          referenceNo: _referenceNoCtrl.text.trim(),
          date: _dateCtrl.text.trim(),
          password: _passwordCtrl.text.trim(),
        );
        _showTransactionResult('Refund + Password', result);
      });

  Future<void> _refundWithClientRefAndPassword() =>
      _run('Refund + ClientRef + Password', () async {
        final result = await widget.client.performRefundWithClientReferenceAndPassword(
          amount: _amountCtrl.text.trim(),
          referenceNo: _referenceNoCtrl.text.trim(),
          date: _dateCtrl.text.trim(),
          clientReference: _clientRefCtrl.text.trim(),
          password: _passwordCtrl.text.trim(),
        );
        _showTransactionResult('Refund + ClientRef + Password', result);
      });

  // ─── Reconciliation ───

  Future<void> _reconciliation() => _run('Reconciliation', () async {
        final result = await widget.client.performReconciliation();
        _showReconciliationResult(result);
      });

  // ─── Terminal ───

  Future<void> _terminalInfo() => _run('Terminal Info', () async {
        final info = await widget.client.getTerminalInfo();
        _showResult(
          'Terminal Info\n'
          'Model: ${info.modelName}\n'
          'Terminal ID: ${info.terminalId}\n'
          'Serial: ${info.serialNumber}\n'
          'SIM MNC: ${info.simMnc}',
        );
      });

  // ─── Authorization ───

  Future<void> _authorization() => _run('Authorization', () async {
        final result =
            await widget.client.performAuthorization(_amountCtrl.text.trim());
        _showTransactionResult('Authorization', result);
      });

  Future<void> _authVoid() => _run('Auth Void', () async {
        final result = await widget.client.performAuthorizationVoid(
          amount: _amountCtrl.text.trim(),
          referenceNo: _referenceNoCtrl.text.trim(),
          date: _dateCtrl.text.trim(),
          authCode: _authCodeCtrl.text.trim(),
        );
        _showTransactionResult('Auth Void', result);
      });

  Future<void> _authExtension() => _run('Auth Extension', () async {
        final result = await widget.client.performAuthorizationExtension(
          referenceNo: _referenceNoCtrl.text.trim(),
          date: _dateCtrl.text.trim(),
          authCode: _authCodeCtrl.text.trim(),
        );
        _showTransactionResult('Auth Extension', result);
      });

  // ─── Purchase Advice ───

  Future<void> _purchaseAdvicePartial() => _run('Purchase Advice (Partial)', () async {
        final result = await widget.client.performPurchaseAdvicePartial(
          amount: _amountCtrl.text.trim(),
          referenceNo: _referenceNoCtrl.text.trim(),
          date: _dateCtrl.text.trim(),
          authCode: _authCodeCtrl.text.trim(),
        );
        _showTransactionResult('Purchase Advice (Partial)', result);
      });

  Future<void> _purchaseAdviceFull() => _run('Purchase Advice (Full)', () async {
        final result = await widget.client.performPurchaseAdviceFull(
          amount: _amountCtrl.text.trim(),
          referenceNo: _referenceNoCtrl.text.trim(),
          date: _dateCtrl.text.trim(),
          authCode: _authCodeCtrl.text.trim(),
        );
        _showTransactionResult('Purchase Advice (Full)', result);
      });

  // ─── UI Helpers ───

  Widget _field(TextEditingController ctrl, String label, {String? hint, IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: icon != null ? Icon(icon, size: 20) : null,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      ),
    );
  }

  Widget _opButton(String label, VoidCallback onPressed, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: OutlinedButton.icon(
        onPressed: _loading ? null : onPressed,
        icon: Icon(icon ?? Icons.play_arrow_rounded, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          minimumSize: const Size.fromHeight(42),
        ),
      ),
    );
  }

  Widget _section({
    required String title,
    required IconData icon,
    required List<Widget> children,
    bool initiallyExpanded = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(icon, color: colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        initiallyExpanded: initiallyExpanded,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.host}:${widget.port}'),
        centerTitle: true,
        actions: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Operations list
          Expanded(
            flex: 3,
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              children: [
                // ── Shared input fields ──
                _section(
                  title: 'Input Fields',
                  icon: Icons.edit_note_rounded,
                  initiallyExpanded: true,
                  children: [
                    _field(_amountCtrl, 'Amount', hint: 'e.g. 000000001000', icon: Icons.attach_money),
                    _field(_clientRefCtrl, 'Client Reference', hint: 'Up to 20 chars', icon: Icons.tag),
                    _field(_referenceNoCtrl, 'Reference No', hint: '12 digits', icon: Icons.receipt_long),
                    _field(_dateCtrl, 'Date', hint: 'MMDD', icon: Icons.calendar_today),
                    _field(_authCodeCtrl, 'Auth Code', hint: '6 chars', icon: Icons.verified_user),
                    _field(_passwordCtrl, 'Password', hint: 'For refund ops', icon: Icons.lock_outline),
                  ],
                ),

                // ── Connection ──
                _section(
                  title: 'Connection',
                  icon: Icons.wifi_tethering,
                  children: [
                    _opButton('Check Connection', _checkConnection, icon: Icons.wifi_find),
                    _opButton('Reinitialize', _reinitialize, icon: Icons.refresh),
                    _opButton('Disconnect', _disconnect, icon: Icons.link_off),
                  ],
                ),

                // ── Purchase ──
                _section(
                  title: 'Purchase',
                  icon: Icons.shopping_cart_outlined,
                  children: [
                    _opButton('Purchase', _purchase, icon: Icons.payment),
                    _opButton('Purchase + Client Ref', _purchaseWithClientRef, icon: Icons.payment),
                  ],
                ),

                // ── Transaction History ──
                _section(
                  title: 'Transaction History',
                  icon: Icons.history,
                  children: [
                    _opButton('Get Last Transaction', _getLastTransaction, icon: Icons.receipt),
                    _opButton('Reversal', _reversal, icon: Icons.undo),
                  ],
                ),

                // ── Refund ──
                _section(
                  title: 'Refund',
                  icon: Icons.money_off,
                  children: [
                    _opButton('Refund', _refund),
                    _opButton('Refund + Client Ref', _refundWithClientRef),
                    _opButton('Refund + Password', _refundWithPassword),
                    _opButton('Refund + ClientRef + Password', _refundWithClientRefAndPassword),
                  ],
                ),

                // ── Reconciliation ──
                _section(
                  title: 'Reconciliation',
                  icon: Icons.balance,
                  children: [
                    _opButton('Perform Reconciliation', _reconciliation, icon: Icons.sync),
                  ],
                ),

                // ── Terminal ──
                _section(
                  title: 'Terminal',
                  icon: Icons.point_of_sale,
                  children: [
                    _opButton('Get Terminal Info', _terminalInfo, icon: Icons.info_outline),
                  ],
                ),

                // ── Authorization ──
                _section(
                  title: 'Authorization',
                  icon: Icons.verified_outlined,
                  children: [
                    _opButton('Authorization', _authorization, icon: Icons.lock_open),
                    _opButton('Auth Void', _authVoid, icon: Icons.block),
                    _opButton('Auth Extension', _authExtension, icon: Icons.extension),
                  ],
                ),

                // ── Purchase Advice ──
                _section(
                  title: 'Purchase Advice',
                  icon: Icons.check_circle_outline,
                  children: [
                    _opButton('Partial', _purchaseAdvicePartial, icon: Icons.pie_chart_outline),
                    _opButton('Full', _purchaseAdviceFull, icon: Icons.circle),
                  ],
                ),
              ],
            ),
          ),

          // Result panel
          Container(
            decoration: BoxDecoration(
              color: _resultIsError
                  ? colorScheme.errorContainer.withValues(alpha: 0.4)
                  : colorScheme.surfaceContainerHighest,
              border: Border(
                top: BorderSide(color: colorScheme.outlineVariant),
              ),
            ),
            constraints: const BoxConstraints(minHeight: 100, maxHeight: 200),
            width: double.infinity,
            child: _resultText.isEmpty
                ? Center(
                    child: Text(
                      'Results will appear here',
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: SelectableText(
                      _resultText,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        color: _resultIsError
                            ? colorScheme.onErrorContainer
                            : colorScheme.onSurface,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
