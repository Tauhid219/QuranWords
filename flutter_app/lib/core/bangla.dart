const _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

/// Converts Western digits in [value] to Bangla digits: 12 → ১২.
String bn(Object value) {
  return value.toString().replaceAllMapped(
        RegExp(r'[0-9]'),
        (m) => _bnDigits[int.parse(m[0]!)],
      );
}

/// Two-digit Bangla number: 1 → ০১.
String bn2(int value) => bn(value.toString().padLeft(2, '0'));
