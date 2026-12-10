
class WafiOperation {
  final String? customerName;
  final String? operationType;
  final int? amount;
  final String? description;
  final String originalText;
  final bool isClear;
  final String? message;

  const WafiOperation({
    required this.customerName,
    required this.operationType,
    required this.amount,
    required this.description,
    required this.originalText,
    required this.isClear,
    this.message,
  });
}

class WafiParser {
  static const Map<String, int> _numbers = {
    'صفر': 0,
    'واحد': 1,
    'واحدة': 1,
    'واحده': 1,
    'اثنين': 2,
    'اثنتين': 2,
    'اثنان': 2,
    'ثلاثة': 3,
    'ثلاثه': 3,
    'ثلاث': 3,
    'اربعة': 4,
    'اربعه': 4,
    'أربعة': 4,
    'أربعه': 4,
    'اربع': 4,
    'خمسة': 5,
    'خمسه': 5,
    'خمس': 5,
    'ستة': 6,
    'سته': 6,
    'ست': 6,
    'سبعة': 7,
    'سبعه': 7,
    'سبع': 7,
    'ثمانية': 8,
    'ثمانيه': 8,
    'ثمان': 8,
    'تسعة': 9,
    'تسعه': 9,
    'تسع': 9,
    'عشرة': 10,
    'عشره': 10,
    'عشر': 10,
    'احد عشر': 11,
    'اثنا عشر': 12,
    'ثلاثة عشر': 13,
    'اربعة عشر': 14,
    'خمسة عشر': 15,
    'ستة عشر': 16,
    'سبعة عشر': 17,
    'ثمانية عشر': 18,
    'تسعة عشر': 19,
    'عشرين': 20,
    'عشرون': 20,
    'ثلاثين': 30,
    'ثلاثون': 30,
    'اربعين': 40,
    'أربعين': 40,
    'خمسين': 50,
    'ستين': 60,
    'سبعين': 70,
    'ثمانين': 80,
    'تسعين': 90,
    'مئة': 100,
    'مائه': 100,
    'مائة': 100,
    'ميه': 100,
    'مئتين': 200,
    'مائتين': 200,
    'ثلاثمئة': 300,
    'اربعمئة': 400,
    'أربعمئة': 400,
  };

  static const Set<String> _debtWords = {
    'اخذ',
    'أخذ',
    'اشترى',
    'اشتري',
    'سجل',
    'سجّل',
    'عليه',
    'دين',
    'مشتريات',
    'حساب',
  };

  static const Set<String> _paymentWords = {
    'دفع',
    'سدد',
    'سدّد',
    'سلم',
    'رجع',
    'حول',
    'حوّل',
    'استلم',
    'سداد',
  };

  static String _normalize(String text) {
    return text
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9')
        .replaceAll(RegExp(r'[،,.!?؟]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .toLowerCase();
  }

  static int? _readNumber(List<String> words) {
    if (words.isEmpty) return null;

    final cleaned = words
        .where((word) => word != 'و')
        .toList();

    if (cleaned.isEmpty) return null;

    // الأرقام المكتوبة بالأرقام
    if (cleaned.length == 1) {
      final number = int.tryParse(cleaned.first);
      if (number != null) return number;
    }

    int total = 0;
    int current = 0;
    bool found = false;

    for (int i = 0; i < cleaned.length; i++) {
      final word = cleaned[i];

      final numeric = int.tryParse(word);

      if (numeric != null) {
        current += numeric;
        found = true;
        continue;
      }

      // الأعداد المركبة مثل خمسة عشر
      if (i + 1 < cleaned.length) {
        final pair = '$word ${cleaned[i + 1]}';
        final pairValue = _numbers[pair];

        if (pairValue != null) {
          current += pairValue;
          found = true;
          i++;
          continue;
        }
      }

      final value = _numbers[word];

      if (value != null) {
        current += value;
        found = true;
        continue;
      }

      if (word == 'الف' || word == 'الاف' || word == 'الفين') {
        total += (current == 0 ? 1 : current) * 1000;
        current = 0;
        found = true;
        continue;
      }

      if (word == 'مليون') {
        total += (current == 0 ? 1 : current) * 1000000;
        current = 0;
        found = true;
        continue;
      }

      // كلمات الربط مثل "ريال"
      if (word == 'ريال' || word == 'ريالات') {
        continue;
      }

      // لا نسمح بتجاوز كلمة غير معروفة داخل المبلغ.
      if (found) return null;
    }

    if (!found) return null;

    return total + current;
  }

  static WafiOperation parse(String originalText) {
    final text = _normalize(originalText);

    final words = text.split(' ');

    final isPayment = words.any(_paymentWords.contains);
    final isDebt = words.any(_debtWords.contains);

    String? operationType;

    if (isPayment && !isDebt) {
      operationType = 'payment';
    } else if (isDebt && !isPayment) {
      operationType = 'debt';
    }

    // استخراج المبلغ من أول مجموعة كلمات رقمية.
    int? amount;
    int? amountStart;
    int? amountEnd;

    for (int start = 0; start < words.length; start++) {
      final candidate = <String>[];

      for (int end = start; end < words.length; end++) {
        final word = words[end];

        final isNumber = int.tryParse(word) != null ||
            _numbers.containsKey(word) ||
            _numbers.containsKey(
              end + 1 < words.length
                  ? '$word ${words[end + 1]}'
                  : '',
            ) ||
            word == 'الف' ||
            word == 'الاف' ||
            word == 'الفين' ||
            word == 'مليون';

        if (!isNumber) break;

        candidate.add(word);

        final parsed = _readNumber(candidate);

        if (parsed != null && parsed > 0) {
          amount = parsed;
          amountStart = start;
          amountEnd = end;
        }
      }

      if (amount != null) break;
    }

    // استخراج اسم العميل من الكلام السابق للمبلغ.
    String? customerName;

    if (amountStart != null) {
      final beforeAmount = words.sublist(0, amountStart);

      final ignoredWords = {
        'وافي',
        'يا',
        'سجل',
        'سجّل',
        'على',
        'علي',
        'لـ',
        'لي',
        'ل',
        'حق',
        'قيمة',
        'من',
        'دفع',
        'سدد',
        'سدّد',
        'اخذ',
        'أخذ',
        'اشترى',
        'اشتري',
        'العميل',
        'الزبون',
      };

      final nameWords = beforeAmount
          .where((word) => !ignoredWords.contains(word))
          .where((word) => int.tryParse(word) == null)
          .toList();

      if (nameWords.isNotEmpty) {
        customerName = nameWords.join(' ');
      }
    }

    // الوصف: الكلمات التي تأتي بعد المبلغ.
    String? description;

    if (amountEnd != null && amountEnd + 1 < words.length) {
      final remaining = words.sublist(amountEnd + 1);

      final descriptionWords = remaining
          .where((word) =>
              word != 'ريال' &&
              word != 'ريالات' &&
              word != 'ريالاً')
          .toList();

      if (descriptionWords.isNotEmpty) {
        description = descriptionWords.join(' ');
      }
    }

    final isClear = customerName != null &&
        customerName.isNotEmpty &&
        amount != null &&
        amount > 0 &&
        operationType != null;

    String? message;

    if (operationType == null) {
      message = 'هل العملية دين جديد أم سداد؟';
    } else if (customerName == null) {
      message = 'ما اسم العميل؟';
    } else if (amount == null || amount <= 0) {
      message = 'كم المبلغ؟';
    }

    return WafiOperation(
      customerName: customerName,
      operationType: operationType,
      amount: amount,
      description: description,
      originalText: originalText,
      isClear: isClear,
      message: message,
    );
  }
}
