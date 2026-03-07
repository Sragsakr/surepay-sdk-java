/// Decodes an incoming request payload based on function ID.
class RequestDecoder {
  /// Decode the payload portion (after the 4-char function ID) into a
  /// human-readable field map.
  static Map<String, String> decode(String functionId, String payload) {
    switch (functionId) {
      // Check connection / Reinit — no payload
      case '0001':
      case '0007':
        return {};

      // Get last transaction — no payload
      case '0002':
        return {};

      // Reversal — no payload
      case '0003':
        return {};

      // Refund: amount(12) + referenceNo(12) + date(8)
      case '0004':
        return _decodeRefund(payload);

      // Purchase: amount(12)
      case '0005':
        return _decodePurchase(payload);

      // Purchase + client ref: amount(12) + clientRef(20)
      case '0006':
        return _decodePurchaseWithClientRef(payload);

      // Reconciliation — no payload
      case '0008':
        return {};

      // Refund + client ref: amount(12) + referenceNo(12) + date(8) + clientRef(20)
      case '0009':
        return _decodeRefundWithClientRef(payload);

      // Terminal info — no payload
      case '0010':
        return {};

      // Authorization: amount(12)
      case '0011':
        return _decodePurchase(payload);

      // Auth void: amount(12) + referenceNo(12) + date(8) + authCode(6)
      case '0012':
        return _decodeAuthVoid(payload);

      // Auth extension: referenceNo(12) + date(8) + authCode(6)
      case '0013':
        return _decodeAuthExtension(payload);

      // Purchase advice partial/full: amount(12) + referenceNo(12) + date(8) + authCode(6)
      case '0014':
      case '0015':
        return _decodeAuthVoid(payload);

      // Refund + password: amount(12) + referenceNo(12) + date(8) + password(5)
      case '0017':
        return _decodeRefundWithPassword(payload);

      // Refund + clientRef + password: amount(12) + referenceNo(12) + date(8) + clientRef(20) + password(5)
      case '0018':
        return _decodeRefundWithClientRefAndPassword(payload);

      default:
        return {'raw': payload};
    }
  }

  static Map<String, String> _decodePurchase(String p) {
    if (p.length < 12) return {'raw': p};
    final amount = _formatAmount(p.substring(0, 12));
    return {'Amount': amount};
  }

  static Map<String, String> _decodePurchaseWithClientRef(String p) {
    if (p.length < 32) return {'raw': p};
    return {
      'Amount': _formatAmount(p.substring(0, 12)),
      'Client Ref': p.substring(12, 32).trim(),
    };
  }

  static Map<String, String> _decodeRefund(String p) {
    if (p.length < 32) return {'raw': p};
    return {
      'Amount': _formatAmount(p.substring(0, 12)),
      'Reference No': p.substring(12, 24),
      'Date': _formatDate(p.substring(24, 32)),
    };
  }

  static Map<String, String> _decodeRefundWithClientRef(String p) {
    if (p.length < 52) return {'raw': p};
    return {
      'Amount': _formatAmount(p.substring(0, 12)),
      'Reference No': p.substring(12, 24),
      'Date': _formatDate(p.substring(24, 32)),
      'Client Ref': p.substring(32, 52).trim(),
    };
  }

  static Map<String, String> _decodeAuthVoid(String p) {
    if (p.length < 38) return {'raw': p};
    return {
      'Amount': _formatAmount(p.substring(0, 12)),
      'Reference No': p.substring(12, 24),
      'Date': _formatDate(p.substring(24, 32)),
      'Auth Code': p.substring(32, 38),
    };
  }

  static Map<String, String> _decodeAuthExtension(String p) {
    if (p.length < 26) return {'raw': p};
    return {
      'Reference No': p.substring(0, 12),
      'Date': _formatDate(p.substring(12, 20)),
      'Auth Code': p.substring(20, 26),
    };
  }

  static Map<String, String> _decodeRefundWithPassword(String p) {
    if (p.length < 37) return {'raw': p};
    return {
      'Amount': _formatAmount(p.substring(0, 12)),
      'Reference No': p.substring(12, 24),
      'Date': _formatDate(p.substring(24, 32)),
      'Password': p.substring(32, 37),
    };
  }

  static Map<String, String> _decodeRefundWithClientRefAndPassword(String p) {
    if (p.length < 57) return {'raw': p};
    return {
      'Amount': _formatAmount(p.substring(0, 12)),
      'Reference No': p.substring(12, 24),
      'Date': _formatDate(p.substring(24, 32)),
      'Client Ref': p.substring(32, 52).trim(),
      'Password': p.substring(52, 57),
    };
  }

  /// Converts "000000001000" → "10.00"
  static String _formatAmount(String raw) {
    final value = int.tryParse(raw) ?? 0;
    return (value / 100).toStringAsFixed(2);
  }

  /// Converts "01022026" → "01/02/2026"
  static String _formatDate(String raw) {
    if (raw.length != 8) return raw;
    return '${raw.substring(0, 2)}/${raw.substring(2, 4)}/${raw.substring(4, 8)}';
  }
}
