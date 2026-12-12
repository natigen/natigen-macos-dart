import 'dart:ffi';

import 'package:natigen_coregraphics/natigen_coregraphics.dart';

void main() {
  final rectangle = Struct.create<CGRect>();
  rectangle.origin.x = 10;
  rectangle.origin.y = 20;
  rectangle.size.width = 80;
  rectangle.size.height = 30;
  final point = Struct.create<CGPoint>();
  point.x = 11;
  point.y = 21;
  if (!CGRectContainsPoint(rectangle, point)) {
    throw StateError('known inside point was rejected');
  }
  point.x = -1;
  if (CGRectContainsPoint(rectangle, point)) {
    throw StateError('known outside point was accepted');
  }
  print('CoreGraphics: CGRectContainsPoint passed inside/outside cases');
}
