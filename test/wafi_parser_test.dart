
import 'package:flutter_test/flutter_test.dart';
import '../lib/wafi_parser.dart';

void main() {
  group('Wafi Parser Tests', () {
    test('يفهم تسجيل دين جديد', () {
      final result = WafiParser.parse(
        'سجل على سالم عشرة آلاف ريال مشتريات اليوم',
      );

      expect(result.customerName, 'سالم');
      expect(result.operationType, 'debt');
      expect(result.amount, 10000);
      expect(result.isClear, true);
    });

    test('يفهم عملية سداد', () {
      final result = WafiParser.parse(
        'سالم دفع خمسة آلاف',
      );

      expect(result.customerName, 'سالم');
      expect(result.operationType, 'payment');
      expect(result.amount, 5000);
      expect(result.isClear, true);
    });

    test('يفهم دين بقيمة عشرين ألف', () {
      final result = WafiParser.parse(
        'على محمد عشرين ألف قيمة بضاعة',
      );

      expect(result.customerName, 'محمد');
      expect(result.operationType, 'debt');
      expect(result.amount, 20000);
      expect(result.isClear, true);
    });

    test('لا يحفظ العملية إذا لم يذكر المبلغ', () {
      final result = WafiParser.parse(
        'سجل على سالم مشتريات اليوم',
      );

      expect(result.isClear, false);
    });
  });
}
