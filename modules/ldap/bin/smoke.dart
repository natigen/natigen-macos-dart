import 'dart:ffi';

import 'package:natigen_ldap/natigen_ldap.dart';

void main() {
  // LDAP_SUCCESS and LDAP_PROTOCOL_ERROR; no connection is opened.
  final success = ldap_err2string(0).cast<Uint8>();
  final protocolError = ldap_err2string(2).cast<Uint8>();
  if (success == nullptr ||
      protocolError == nullptr ||
      success.value == 0 ||
      protocolError.value == 0 ||
      success.address == protocolError.address) {
    throw StateError('Unexpected LDAP error message pointers');
  }
  print('LDAP: success and protocol error have distinct nonempty messages');
}
