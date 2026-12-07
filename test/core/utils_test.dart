import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jamz/core/core.dart';

String _jwtWithExp(DateTime exp) {
  String part(Map<String, dynamic> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.'
      '${part({'sub': '1', 'exp': exp.millisecondsSinceEpoch ~/ 1000})}.sig';
}

void main() {
  group('AppCurrency.format', () {
    test('uses Indian grouping for INR', () {
      expect(AppCurrency.inr.format(999), '999');
      expect(AppCurrency.inr.format(30000), '30,000');
      expect(AppCurrency.inr.format(100000), '1,00,000');
      expect(AppCurrency.inr.format(12345678), '1,23,45,678');
    });

    test('uses thousands grouping for other currencies', () {
      expect(AppCurrency.usd.format(1234567), '1,234,567');
      expect(AppCurrency.parse(r'$1,234,567'), 1234567);
    });
  });

  group('Validators', () {
    test('email', () {
      expect(Validators.email('kislay@example.com'), isNull);
      expect(Validators.email('bad'), isNotNull);
      expect(Validators.email(''), 'Email is required');
    });

    test('phone accepts 10–15 digits and normalises', () {
      expect(Validators.phone('+91 98765 43210'), isNull);
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.normalizePhone(' +91 98765-43210 '), '+919876543210');
    });

    test('password needs 8+ characters', () {
      expect(Validators.password('short'), isNotNull);
      expect(Validators.password('supersecret123'), isNull);
    });
  });

  group('JwtUtils.isExpired', () {
    test('future exp is valid, past exp is expired', () {
      final now = DateTime.now();
      expect(JwtUtils.isExpired(_jwtWithExp(now.add(const Duration(hours: 1)))),
          isFalse);
      expect(
          JwtUtils.isExpired(
              _jwtWithExp(now.subtract(const Duration(minutes: 1)))),
          isTrue);
    });

    test('garbage is treated as expired', () {
      expect(JwtUtils.isExpired('not-a-token'), isTrue);
    });
  });
}
