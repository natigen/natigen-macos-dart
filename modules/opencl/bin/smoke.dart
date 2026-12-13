import 'dart:ffi';

import 'package:natigen_opencl/natigen_opencl.dart';

void main() {
  final result = clGetPlatformIDs(0, nullptr, nullptr);
  if (result != -30) {
    throw StateError('Expected CL_INVALID_VALUE (-30), got $result');
  }
  print('OpenCL: invalid-argument call returned CL_INVALID_VALUE');
}
