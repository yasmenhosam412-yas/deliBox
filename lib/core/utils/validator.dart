import 'package:flutter/services.dart';

class AppValidator {
  static final RegExp _localPhone = RegExp(r'^01[0125][0-9]{8}$');
  static final RegExp _nationalMobile = RegExp(r'^(10|11|12|15)');

  /// Converts Arabic digits and Egyptian international forms to `01xxxxxxxxx`.
  ///
  /// `2010xxxxxxxx`, `+2010xxxxxxxx`, and `002010xxxxxxxx` become `010xxxxxxxx`.
  static String normalizePhoneNumber(String? value) {
    if (value == null) return '';

    var digits = digitsOnly(value);

    if (digits.startsWith('0020') && digits.length >= 14) {
      digits = digits.substring(4);
    } else if (digits.startsWith('20') && digits.length >= 12) {
      digits = digits.substring(2);
    }

    if (digits.length == 10 && _nationalMobile.hasMatch(digits)) {
      digits = '0$digits';
    }

    return digits;
  }

  static String digitsOnly(String value) {
    return _toWesternDigits(value).replaceAll(RegExp(r'\D'), '');
  }

  static String? validatePhoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'من فضلك أدخل رقم الهاتف';
    }

    final phone = normalizePhoneNumber(value);
    if (!_localPhone.hasMatch(phone)) {
      return 'رقم الهاتف غير صحيح (مثال: 01xxxxxxxxx)';
    }
    return null;
  }

  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'برجاء إدخال الكود كاملاً';
    }
    return null;
  }

  static String _toWesternDigits(String input) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      final arabicIndex = arabic.indexOf(char);
      if (arabicIndex != -1) {
        buffer.write(arabicIndex);
        continue;
      }
      final persianIndex = persian.indexOf(char);
      if (persianIndex != -1) {
        buffer.write(persianIndex);
        continue;
      }
      buffer.write(char);
    }
    return buffer.toString();
  }
}

/// Keeps Egyptian phone input as digits and rewrites `2010…` to `010…`.
class EgyptianPhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = format(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  static String format(String raw) {
    final digits = AppValidator.digitsOnly(raw);
    final normalized = AppValidator.normalizePhoneNumber(digits);

    if (normalized != digits) {
      return normalized.length > 11 ? normalized.substring(0, 11) : normalized;
    }

    if (digits.startsWith('0020')) {
      return digits.length > 14 ? digits.substring(0, 14) : digits;
    }
    if (digits.startsWith('20')) {
      return digits.length > 12 ? digits.substring(0, 12) : digits;
    }
    if (digits.startsWith('0')) {
      return digits.length > 11 ? digits.substring(0, 11) : digits;
    }
    if (digits.startsWith('1')) {
      return digits.length > 10 ? digits.substring(0, 10) : digits;
    }
    return digits.length > 11 ? digits.substring(0, 11) : digits;
  }
}
