import 'package:natigen_corefoundation/natigen_corefoundation.dart';

void main() {
  final first = CFStringGetTypeID();
  if (first <= 0 || CFStringGetTypeID() != first) {
    throw StateError('CoreFoundation returned an invalid CFString type ID');
  }
  print('CoreFoundation: CFStringGetTypeID = $first');
}
