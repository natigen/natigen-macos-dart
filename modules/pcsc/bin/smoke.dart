import 'dart:ffi';

import 'package:natigen_pcsc/natigen_pcsc.dart';

void main() {
  final description = pcsc_stringify_error(0).cast<Uint8>();
  if (description == nullptr || description.value == 0) {
    throw StateError('PCSC returned an empty success description');
  }
  print('PCSC: native success description is non-empty');
}
