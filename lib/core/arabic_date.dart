const _weekdays = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
const _months = [
  'كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران',
  'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول',
];
const _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

String arabicDigits(Object v) =>
    v.toString().split('').map((c) {
      final d = int.tryParse(c);
      return d == null ? c : _digits[d];
    }).join();

/// e.g. "الثلاثاء · ١ كانون الأول"
String arabicDate(DateTime d) =>
    '${_weekdays[d.weekday - 1]} · ${arabicDigits(d.day)} ${_months[d.month - 1]}';

String two(int v) => v.toString().padLeft(2, '0');
