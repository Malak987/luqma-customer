import 'package:flutter/services.dart';

/// Strict Egyptian mobile phone rules shared by every phone field.
///
/// Only 11-digit local mobiles starting with 010, 011, 012 or 015 are valid.
/// Arabic-Indic digits are converted to ASCII while typing, and a pasted
/// `+20` or `0020` prefix is converted to the leading `0` **before** the
/// 11-digit limit is applied. Foreign country codes, invalid characters and
/// extra digits are rejected outright — never truncated into a valid number.
abstract final class EgyptianPhone {
  static const int length = 11;

  static final RegExp _pattern = RegExp(r'^01[0125][0-9]{8}$');
  static final RegExp _separators = RegExp(r'[\s().-]');
  static final RegExp _nonDigits = RegExp(r'[^0-9]');

  static const Map<String, String> _arabicDigits = <String, String>{
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
    // Extended Arabic-Indic digits (Persian / Urdu keyboards).
    '۰': '0',
    '۱': '1',
    '۲': '2',
    '۳': '3',
    '۴': '4',
    '۵': '5',
    '۶': '6',
    '۷': '7',
    '۸': '8',
    '۹': '9',
  };

  static String toAsciiDigits(String value) {
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      final character = String.fromCharCode(rune);
      buffer.write(_arabicDigits[character] ?? character);
    }
    return buffer.toString();
  }

  /// Returns the normalized local number (up to 11 digits), or `null` when
  /// the input cannot be accepted at all.
  ///
  /// A short result is intentional so the user can type progressively and the
  /// form validator can explain why fewer than 11 digits is not enough.
  static String? normalize(String raw) {
    var text = toAsciiDigits(raw).replaceAll(_separators, '');
    if (text.startsWith('+20')) {
      text = '0${text.substring(3)}';
    } else if (text.startsWith('0020')) {
      text = '0${text.substring(4)}';
    } else if (text.startsWith('+') || text.startsWith('00')) {
      return null;
    }
    if (text.length > length || _nonDigits.hasMatch(text)) {
      return null;
    }
    return text;
  }

  /// True only for a complete 11-digit Egyptian mobile number.
  static bool isValid(String? value) {
    final normalized = normalize((value ?? '').trim());
    return normalized != null && _pattern.hasMatch(normalized);
  }
}

/// Enforces [EgyptianPhone] on every edit of a phone field.
///
/// The 12th digit (or any paste that normalizes to more than 11 digits) is
/// rejected by returning the previous value, so excess digits are never
/// silently dropped and accepted as a shorter number.
class EgyptianPhoneInputFormatter extends TextInputFormatter {
  const EgyptianPhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = EgyptianPhone.normalize(newValue.text);
    if (digits == null) return oldValue;

    var offset = digits.length;
    if (newValue.selection.isCollapsed &&
        newValue.selection.baseOffset >= 0 &&
        newValue.selection.baseOffset < newValue.text.length) {
      final prefix = EgyptianPhone.normalize(
        newValue.text.substring(0, newValue.selection.baseOffset),
      );
      if (prefix != null) {
        offset = prefix.length.clamp(0, digits.length);
      }
    }
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: offset),
      composing: TextRange.empty,
    );
  }
}
