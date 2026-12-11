import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

Uint8List protectWindowsData(Uint8List input, {required bool protect}) {
  final inputData = calloc.allocate<Uint8>(input.length);
  inputData.asTypedList(input.length).setAll(0, input);
  final inputBlob = calloc.allocate<CRYPT_INTEGER_BLOB>(1);
  inputBlob.ref
    ..cbData = input.length
    ..pbData = inputData;
  final outputBlob = calloc.allocate<CRYPT_INTEGER_BLOB>(1);
  try {
    final result = protect
        ? CryptProtectData(inputBlob, null, nullptr, nullptr, 0, outputBlob)
        : CryptUnprotectData(inputBlob, null, nullptr, nullptr, 0, outputBlob);
    if (!result.value) {
      throw StateError(
        'Windows no pudo proteger las credenciales locales '
        '(0x${result.error.toRadixString(16)}).',
      );
    }
    return Uint8List.fromList(
      outputBlob.ref.pbData.asTypedList(outputBlob.ref.cbData),
    );
  } finally {
    if (outputBlob.ref.pbData.address != 0) {
      LocalFree(HLOCAL(outputBlob.ref.pbData.cast()));
    }
    calloc
      ..free(outputBlob)
      ..free(inputBlob)
      ..free(inputData);
  }
}
