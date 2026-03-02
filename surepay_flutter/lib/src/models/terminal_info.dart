class TerminalInfo {
  final String modelName;
  final String terminalId;
  final String serialNumber;
  final int simMnc;
  const TerminalInfo({required this.modelName, required this.terminalId, required this.serialNumber, required this.simMnc});
  @override
  String toString() => 'TerminalInfo(model: $modelName, tid: $terminalId, serial: $serialNumber, mnc: $simMnc)';
}
