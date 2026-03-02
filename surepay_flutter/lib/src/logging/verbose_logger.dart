class VerboseLogger {
  final bool enabled;
  final void Function(String)? logSink;

  const VerboseLogger({this.enabled = false, this.logSink});

  void logRequest(String functionId, String payload) {
    if (!enabled) return;
    final sink = logSink ?? print;
    sink('[SurePay] >> FN:$functionId ${_maskSensitive(payload)}');
  }

  void logResponse(String rawResponse) {
    if (!enabled) return;
    final sink = logSink ?? print;
    sink('[SurePay] << ${_maskSensitive(rawResponse)}');
  }

  void logError(String message) {
    if (!enabled) return;
    final sink = logSink ?? print;
    sink('[SurePay] ERROR: $message');
  }

  String _maskSensitive(String input) {
    return input.replaceAllMapped(
      RegExp(r'\d{13,19}'),
      (m) {
        final s = m.group(0)!;
        return '${s.substring(0, 6)}******${s.substring(s.length - 4)}';
      },
    );
  }
}
