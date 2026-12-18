import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('app_es.arb no tiene claves duplicadas', () {
    final lines = File('lib/l10n/app_es.arb').readAsLinesSync();
    final key = RegExp(r'^  "([^"]+)":');
    final seen = <String>{};
    final duplicated = <String>[];
    for (final line in lines) {
      final match = key.firstMatch(line);
      if (match == null) continue;
      if (!seen.add(match.group(1)!)) duplicated.add(match.group(1)!);
    }
    expect(duplicated, isEmpty);
  });
}
