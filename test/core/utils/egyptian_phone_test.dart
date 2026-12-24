import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luqma_app/core/utils/egyptian_phone.dart';
import 'package:luqma_app/core/utils/validators.dart';

TextEditingValue _value(String text, [int? cursor]) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor ?? text.length),
    );

void main() {
  const formatter = EgyptianPhoneInputFormatter();

  group('EgyptianPhone.normalize', () {
    test('converts Arabic-Indic digits to ASCII', () {
      expect(EgyptianPhone.normalize('٠١٠١٢٣٤٥٦٧٨'), '01012345678');
      expect(EgyptianPhone.normalize('۰۱۱۲۳۴۵۶۷۸۹'), '01123456789');
    });

    test('converts pasted +20 and 0020 prefixes before the 11-digit limit', () {
      expect(EgyptianPhone.normalize('+201012345678'), '01012345678');
      expect(EgyptianPhone.normalize('00201012345678'), '01012345678');
      expect(EgyptianPhone.normalize('+20 100 123 4567'), '01012345678');
    });

    test('rejects other country codes and extra digits instead of truncating',
        () {
      expect(EgyptianPhone.normalize('+966501234567'), isNull);
      expect(EgyptianPhone.normalize('+201234567890'), isNull);
      expect(EgyptianPhone.normalize('00201234567890'), isNull);
      expect(EgyptianPhone.normalize('010123456789'), isNull);
      expect(EgyptianPhone.normalize('01012345678a'), isNull);
    });

    test('strips separators so the field holds digits only', () {
      expect(EgyptianPhone.normalize('010-1234-5678'), '01012345678');
      expect(EgyptianPhone.normalize('(010) 1234 5678'), '01012345678');
    });
  });

  group('Validators.phoneNumber', () {
    test('accepts exactly 11 digits starting with 010, 011, 012 or 015', () {
      for (final phone in <String>[
        '01012345678',
        '01112345678',
        '01212345678',
        '01512345678',
        '+201012345678',
        '00201112345678',
        '٠١٠١٢٣٤٥٦٧٨',
      ]) {
        expect(Validators.phoneNumber(phone), isNull, reason: phone);
      }
    });

    test('rejects fewer than 11 digits and more than 11 digits', () {
      expect(Validators.phoneNumber(''), ValidationErrorKey.requiredField);
      expect(Validators.phoneNumber('0101234567'),
          ValidationErrorKey.invalidPhoneNumber);
      expect(Validators.phoneNumber('01012345678'), isNull);
      expect(Validators.phoneNumber('010123456789'),
          ValidationErrorKey.invalidPhoneNumber);
      expect(Validators.phoneNumber('+2010123456789'),
          ValidationErrorKey.invalidPhoneNumber);
    });

    test('rejects wrong prefixes and foreign numbers', () {
      for (final phone in <String>[
        '01312345678',
        '01412345678',
        '02012345678',
        '+966501234567',
        '+201234567890',
        '0012012345678',
      ]) {
        expect(Validators.phoneNumber(phone),
            ValidationErrorKey.invalidPhoneNumber,
            reason: phone);
      }
    });
  });

  group('EgyptianPhoneInputFormatter', () {
    test('blocks the 12th digit without truncating or accepting the edit',
        () {
      const eleven = '01012345678';
      final result = formatter.formatEditUpdate(
        _value(eleven),
        _value('${eleven}9'),
      );
      expect(result.text, eleven);
    });

    test('converts Arabic digits while typing', () {
      final result = formatter.formatEditUpdate(
        _value('010'),
        _value('٠١٠١٢٣٤٥٦٧٨'),
      );
      expect(result.text, '01012345678');
    });

    test('normalizes a +20 or 0020 paste to the 01 local form', () {
      expect(
        formatter.formatEditUpdate(
          TextEditingValue.empty,
          _value('+201012345678'),
        ).text,
        '01012345678',
      );
      expect(
        formatter.formatEditUpdate(
          TextEditingValue.empty,
          _value('00201123456789'),
        ).text,
        '01123456789',
      );
    });

    test('rejects a paste whose normalized form exceeds 11 digits', () {
      const previous = '01012345678';
      final tooLong = formatter.formatEditUpdate(
        _value(previous),
        _value('+2010123456789'),
      );
      expect(tooLong.text, previous);

      final pastedIntoEmpty = formatter.formatEditUpdate(
        TextEditingValue.empty,
        _value('010123456789'),
      );
      expect(pastedIntoEmpty.text, isEmpty);
    });

    test('rejects foreign country codes and non-digit characters', () {
      const previous = '0101234';
      expect(
        formatter.formatEditUpdate(
          _value(previous),
          _value('+966501234567'),
        ).text,
        previous,
      );
      expect(
        formatter.formatEditUpdate(
          _value(previous),
          _value('0101234a'),
        ).text,
        previous,
      );
    });

    test('keeps only digits when separators are pasted', () {
      expect(
        formatter.formatEditUpdate(
          TextEditingValue.empty,
          _value('010-1234-5678'),
        ).text,
        '01012345678',
      );
    });
  });
}
