import 'package:natigen_openal/natigen_openal.dart';

void main() {
  final result = alGetError();
  // In the absence of a context, allow either no error or invalid operation.
  if (result != 0 && result != 0xA004) {
    throw StateError('Unexpected OpenAL status: $result');
  }
  print('OpenAL: alGetError without a context = $result');
}
