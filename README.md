# Natigen macOS Dart

Dart FFI bindings for public macOS SDK APIs, generated with [Natigen CLI](https://github.com/natigen/natigen-cli) and the [Natigen Dart worker](https://github.com/natigen/natigen-dart).

This is a modular bindings repository, not a new generator. Each module uses the installed macOS framework; no Apple SDK headers or system binaries are redistributed. Packages are not published to pub.dev yet.

## Modules and validation

The project follows the order of [Natigen macOS Kotlin](https://github.com/natigen/natigen-macos-kotlin/blob/main/plan/T1/task.md). T1 starts with CoreFoundation, then CoreGraphics, CoreServices and LatentSemanticMapping. A representative call is not evidence of whole-framework coverage.

| Module | Supported slice | Native acceptance |
| --- | --- | --- |
| [CoreFoundation](modules/corefoundation) | `CFStringGetTypeID` | Native call passed on macOS arm64. |
| [CoreGraphics](modules/coregraphics) | `CGRectContainsPoint` | Native inside/outside cases passed on macOS arm64. |
| [CoreServices](modules/coreservices) | Legacy `UTTypeConformsTo` (deprecated; no modern UTType projection yet) | Native conformance/nonconformance passed. |
| [LatentSemanticMapping](modules/latentsemanticmapping) | `LSMMapGetTypeID` | Native call passed on macOS arm64. |
| [ColorSync](modules/colorsync) | `ColorSyncProfileGetTypeID` | Native call passed on macOS arm64. |
| [PCSC](modules/pcsc) | `pcsc_stringify_error` | Native call returned a non-empty message on macOS arm64; no access to cards or readers. |
| [OpenAL](modules/openal) | Deprecated `alGetError` | Native call with no audio context passed on macOS arm64. |
| [OpenCL](modules/opencl) | Deprecated `clGetPlatformIDs` | Native invalid-argument check passed on macOS arm64; no device operations. |
| [LDAP](modules/ldap) | Deprecated `ldap_err2string` | Native status strings verified on macOS arm64; no connections or accounts. |
| [Kerberos](modules/kerberos) | Deprecated `krb5_enctype_to_string` | Two distinct descriptions matched a direct C probe on macOS arm64; no credentials, context or network. |

The source batch after T1 is [T2](https://github.com/natigen/natigen-macos-kotlin/blob/main/plan/T2/task.md). It starts with ColorSync, then PCSC, OpenAL, OpenCL, and DiscRecording.

DiscRecording is not included yet: the SDK declarations compiled, but a direct native C run on macOS arm64 returned zero from both `DRBurnGetTypeID` and `DRTrackGetTypeID`. This is not a runtime acceptance pass. No devices or burn operations were used.

[T3](https://github.com/natigen/natigen-macos-kotlin/blob/main/plan/T3/task.md) starts with LDAP and Kerberos; Tcl and DirectoryService are not yet verified.

## Use and regenerate

Use Dart 3.13+ with a macOS target. From a consumer, add `natigen_corefoundation` as a dependency on the Git repository and path `modules/corefoundation`, or use a local path to that module. Its Dart native-assets hook resolves the system CoreFoundation framework without bundling it. Dart and a separate Flutter dependency smoke test passed for CoreFoundation on macOS arm64; a packaged Flutter application and macOS x64 have not been tested.

```sh
cd modules/corefoundation
dart pub get
dart analyze
dart run bin/smoke.dart
```

For the reviewed generation, the CLI source is [natigen-cli #1 candidate `86615eb`](https://github.com/natigen/natigen-cli/tree/86615eb42a9cb181fae85d40b7637087bb7a41df), and the native Dart worker was compiled from [`ecb98f3`](https://github.com/natigen/natigen-dart/tree/ecb98f34791d32d895156db157fb844e68f431ad). The CLI PR is not an installed release. Supply binaries built from those revisions:

```sh
python3 tools/generate.py --module corefoundation --cli /path/to/natigen-cli --worker /path/to/natigen-dart --check
```

Run without `--check` to regenerate the checked-in raw binding. The script uses `xcrun` to locate the local SDK and Clang builtin headers, runs the real CLI and its `--check` in a clean scratch package, and compares the generated raw binding byte for byte. The native call was verified with Xcode SDK 27.2 and Dart 3.14.3. The public barrel and system linker hook are handwritten, not generated.
