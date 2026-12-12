import 'dart:ffi' as ffi;

import 'package:ffi/ffi.dart';
import 'package:natigen_coreservices/natigen_coreservices.dart';
import 'package:objective_c/objective_c.dart' as objc;

void main() {
  final lib = ffi.DynamicLibrary.open(
    '/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation',
  );
  final make = lib
      .lookupFunction<
        ffi.Pointer<objc.CFString> Function(
          ffi.Pointer<ffi.Void>,
          ffi.Pointer<Utf8>,
          ffi.Uint32,
        ),
        ffi.Pointer<objc.CFString> Function(
          ffi.Pointer<ffi.Void>,
          ffi.Pointer<Utf8>,
          int,
        )
      >('CFStringCreateWithCString');
  final release = lib
      .lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>)
      >('CFRelease');
  const utf8 = 0x08000100;
  final owned = <ffi.Pointer<objc.CFString>>[];
  ffi.Pointer<objc.CFString> create(String name) {
    final ptr = name.toNativeUtf8();
    try {
      final value = make(ffi.nullptr, ptr, utf8);
      if (value == ffi.nullptr) throw StateError('CFString creation failed');
      owned.add(value);
      return value;
    } finally {
      malloc.free(ptr);
    }
  }

  try {
    final png = create('public.png');
    final image = create('public.image');
    final text = create('public.plain-text');
    // The test verifies the legacy API listed in this module, not newer UTType.
    // ignore: deprecated_member_use_from_same_package
    final positive = UTTypeConformsTo(png, image);
    // ignore: deprecated_member_use_from_same_package
    final negative = UTTypeConformsTo(png, text);
    if (positive != 1 || negative != 0) {
      throw StateError('unexpected conformance results: $positive, $negative');
    }
    print('CoreServices: UTI conformance passed positive/negative cases');
  } finally {
    for (final ref in owned.reversed) {
      release(ref.cast());
    }
  }
}
