// import 'package:flutter_test/flutter_test.dart';
// import 'package:surepay_tcp/surepay_tcp.dart';

// void main() {
//   group('SurePayMessageBuilder', () {
//     test('checkConnection wraps function ID with STX/ETX', () {
//       final msg = SurePayMessageBuilder.checkConnection();
//       expect(msg.first, 0x02);
//       expect(msg.last,  0x03);
//       expect(String.fromCharCodes(msg.sublist(1, msg.length - 1)), '0001');
//     });

//     test('purchase encodes amount as 12-digit padded integer', () {
//       final msg = SurePayMessageBuilder.performPurchase(25.50);
//       final payload = String.fromCharCodes(msg.sublist(1, msg.length - 1));
//       // 25.50 → 2550 halalas → "000000002550"
//       expect(payload, '0005000000002550');
//     });

//     test('purchase 1 fils rounds correctly', () {
//       final msg = SurePayMessageBuilder.performPurchase(0.01);
//       final payload = String.fromCharCodes(msg.sublist(1, msg.length - 1));
//       expect(payload, '0005000000000001');
//     });

//     test('purchaseWithClientRef pads reference to 20 chars', () {
//       final msg = SurePayMessageBuilder.purchaseWithClientRef(10.00, 'ORDER-123');
//       final payload = String.fromCharCodes(msg.sublist(1, msg.length - 1));
//       // FunID(4) + Amount(12) + ClientRef(20) = 36 chars
//       expect(payload.length, 36);
//       expect(payload.substring(16), 'ORDER-12300000000000');
//     });

//     test('throws if client reference exceeds 20 chars', () {
//       expect(
//         () => SurePayMessageBuilder.purchaseWithClientRef(10.00, 'A' * 21),
//         throwsArgumentError,
//       );
//     });

//     test('refund encodes date as DDMMYYYY', () {
//       final msg = SurePayMessageBuilder.performRefund(
//         amount: 50.00,
//         referenceNo: '162657000078',
//         date: DateTime(2022, 11, 7),
//       );
//       final payload = String.fromCharCodes(msg.sublist(1, msg.length - 1));
//       // FunID(4)+Amount(12)+RefNo(12)+Date(8) = 36
//       expect(payload.substring(28, 36), '07112022');
//     });
//   });

//   group('SurePayResponseParser', () {
//     List<int> _frame(String content) =>
//         [0x02, ...content.codeUnits, 0x03];

//     test('parseConnection returns success for "0"', () {
//       final result = SurePayResponseParser.parseConnection(_frame('0'));
//       expect(result, isA<SurePaySuccess<ConnectionResponse>>());
//       expect((result as SurePaySuccess).data.isConnected, true);
//     });

//     test('parseConnection returns failure for error code "-59"', () {
//       final result = SurePayResponseParser.parseConnection(_frame('-59'));
//       expect(result, isA<SurePayFailure<ConnectionResponse>>());
//       expect((result as SurePayFailure).message, contains('No connection'));
//     });

//     test('parseTransaction parses approved transaction', () {
//       final response =
//           '0|506968******1986|mada|220328162707|097635|000|162657000078|201075999568|0.01|2386300060647280';
//       final result = SurePayResponseParser.parseTransaction(_frame(response));
//       expect(result, isA<SurePaySuccess<TransactionResponse>>());
//       final data = (result as SurePaySuccess<TransactionResponse>).data;
//       expect(data.status,      TransactionStatus.approved);
//       expect(data.maskedPan,   '506968******1986');
//       expect(data.cardScheme,  'mada');
//       expect(data.authCode,    '097635');
//       expect(data.referenceNo, '162657000078');
//       expect(data.amount,      '0.01');
//       expect(data.isApproved,  true);
//     });

//     test('parseTransaction parses declined transaction', () {
//       final response =
//           '1|506968******1986|mada|220328162707||051|162657000078|201075999568|0.01|2386300060647280';
//       final result = SurePayResponseParser.parseTransaction(_frame(response));
//       final data = (result as SurePaySuccess<TransactionResponse>).data;
//       expect(data.status,     TransactionStatus.declined);
//       expect(data.isApproved, false);
//       expect(data.authCode,   '');  // empty for declined
//     });

//     test('parseReconciliation detects in-balance', () {
//       final result = SurePayResponseParser.parseReconciliation(
//         _frame('0|003|In Balance'),
//       );
//       expect(result, isA<SurePaySuccess<ReconciliationResponse>>());
//       expect((result as SurePaySuccess).data.inBalance, true);
//     });

//     test('parseTerminalInfo extracts all fields', () {
//       final result = SurePayResponseParser.parseTerminalInfo(
//         _frame('0|MP200|2304142404142404|000315194814449|-1'),
//       );
//       final data = (result as SurePaySuccess<TerminalInfoResponse>).data;
//       expect(data.modelName,    'MP200');
//       expect(data.terminalId,   '2304142404142404');
//       expect(data.serialNumber, '000315194814449');
//       expect(data.simOperator,  'WiFi/Ethernet');
//     });

//     test('integration error -1007 mapped to invalid amount message', () {
//       final result = SurePayResponseParser.parseTransaction(_frame('-1007'));
//       expect(result, isA<SurePayFailure>());
//       expect((result as SurePayFailure).message, contains('Invalid amount'));
//       expect(result.errorCode, -1007);
//     });

//     test('returns failure for malformed frame missing STX', () {
//       final result = SurePayResponseParser.parseConnection([0x01, 0x30, 0x03]);
//       expect(result, isA<SurePayFailure>());
//     });
//   });
// }
