import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/domain/use_cases/isbn_utils.dart';

void main() {
  test('acepta ISBN-13 válidos, con o sin guiones', () {
    expect(IsbnUtils.isValid('9780307474728'), isTrue);
    expect(IsbnUtils.isValid('978-0-307-47472-8'), isTrue);
  });

  test('acepta ISBN-10 válidos, incluida la X final', () {
    expect(IsbnUtils.isValid('0306406152'), isTrue);
    expect(IsbnUtils.isValid('080442957X'), isTrue);
    expect(IsbnUtils.isValid('080442957x'), isTrue);
  });

  test('rechaza dígito de control incorrecto', () {
    expect(IsbnUtils.isValid('9780307474729'), isFalse);
    expect(IsbnUtils.isValid('0306406153'), isFalse);
  });

  test('rechaza longitudes incorrectas y EAN que no son libros', () {
    expect(IsbnUtils.isValid('97803074747'), isFalse);
    expect(IsbnUtils.isValid(''), isFalse);
    // EAN-13 válido pero no empieza por 978/979.
    expect(IsbnUtils.isValid('4006381333931'), isFalse);
  });

  test('normalize quita separadores y pasa X a mayúscula', () {
    expect(IsbnUtils.normalize(' 0-8044-2957-x '), '080442957X');
  });
}
