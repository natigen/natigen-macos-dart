import 'package:natigen_colorsync/natigen_colorsync.dart';

void main() {
  final first = ColorSyncProfileGetTypeID();
  if (first <= 0 || ColorSyncProfileGetTypeID() != first) {
    throw StateError('ColorSync returned an invalid ColorSyncProfile type ID');
  }
  print('ColorSync: ColorSyncProfileGetTypeID = $first');
}
