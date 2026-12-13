/// Utilidades puras para códigos ISBN (sin dependencias de Flutter).
class IsbnUtils {
  const IsbnUtils._();

  /// Deja solo dígitos y la letra X (válida como dígito de control del ISBN-10).
  static String normalize(String raw) =>
      raw.replaceAll(RegExp(r'[^0-9Xx]'), '').toUpperCase();

  static bool isValid(String raw) {
    final code = normalize(raw);
    if (code.length == 10) return _isValidIsbn10(code);
    if (code.length == 13) return _isValidIsbn13(code);
    return false;
  }

  static bool _isValidIsbn10(String code) {
    var sum = 0;
    for (var i = 0; i < 10; i++) {
      final ch = code[i];
      final int value;
      if (ch == 'X') {
        if (i != 9) return false;
        value = 10;
      } else {
        value = int.parse(ch);
      }
      sum += value * (10 - i);
    }
    return sum % 11 == 0;
  }

  static bool _isValidIsbn13(String code) {
    if (code.contains('X')) return false;
    // Los ISBN-13 empiezan por 978 o 979; otros EAN-13 no son libros.
    if (!code.startsWith('978') && !code.startsWith('979')) return false;
    var sum = 0;
    for (var i = 0; i < 13; i++) {
      sum += int.parse(code[i]) * (i.isEven ? 1 : 3);
    }
    return sum % 10 == 0;
  }
}
