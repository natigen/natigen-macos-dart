import 'dart:ffi';

import 'package:natigen_kerberos/natigen_kerberos.dart';

@Native<Pointer<Void> Function(Size)>()
external Pointer<Void> malloc(int bytes);

@Native<Void Function(Pointer<Void>)>()
external void free(Pointer<Void> buffer);

void main() {
  const capacity = 256;
  final allocation = malloc(capacity);
  if (allocation == nullptr) throw StateError('malloc failed');
  try {
    final bytes = allocation.cast<Uint8>().asTypedList(capacity);
    String describe(int enctype) {
      bytes.fillRange(0, bytes.length, 255);
      // ignore: deprecated_member_use
      final result = krb5_enctype_to_string(
        enctype,
        allocation.cast<Char>(),
        capacity,
      );
      final end = bytes.indexOf(0);
      if (result != 0 || end < 1) {
        throw StateError('Unexpected Kerberos status for $enctype: $result');
      }
      return String.fromCharCodes(bytes.take(end));
    }

    // ENCTYPE_AES256/128_CTS_HMAC_SHA1_96; no context or connection.
    final aes256 = describe(18);
    final aes128 = describe(17);
    if (aes256 == aes128) throw StateError('Expected distinct descriptions');
    print('Kerberos: $aes256 / $aes128');
  } finally {
    free(allocation);
  }
}
