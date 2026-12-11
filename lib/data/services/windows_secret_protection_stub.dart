import 'dart:typed_data';

Uint8List protectWindowsData(Uint8List input, {required bool protect}) {
  throw UnsupportedError('Windows DPAPI is unavailable on this platform.');
}
