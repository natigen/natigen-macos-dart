import 'package:natigen_latentsemanticmapping/natigen_latentsemanticmapping.dart';

void main() {
  final first = LSMMapGetTypeID();
  if (first <= 0 || LSMMapGetTypeID() != first) {
    throw StateError(
      'LatentSemanticMapping returned an invalid LSMMap type ID',
    );
  }
  print('LatentSemanticMapping: LSMMapGetTypeID = $first');
}
