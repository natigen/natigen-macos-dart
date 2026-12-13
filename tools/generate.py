"""Generate reviewed macOS Dart binding slices with an explicit Natigen CLI and worker."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
MODULES = {
    "kerberos": ("usr/include/krb5/krb5.h", ["krb5_enctype_to_string"]),
    "ldap": ("usr/include/ldap.h", ["ldap_err2string"]),
    "opencl": ("OpenCL.framework/Headers/cl.h", ["clGetPlatformIDs"]),
    "openal": ("OpenAL.framework/Headers/al.h", ["alGetError"]),
    "pcsc": ("PCSC.framework/Headers/pcsclite.h", ["pcsc_stringify_error"]),
    "colorsync": ("ColorSync.framework/Headers/ColorSyncProfile.h", ["ColorSyncProfileGetTypeID"]),
    "coregraphics": ("CoreGraphics.framework/Headers/CGGeometry.h", ["CGRectContainsPoint"]),
    "coreservices": ("CoreServices.framework/Frameworks/LaunchServices.framework/Headers/UTType.h", ["UTTypeConformsTo"]),
    "latentsemanticmapping": ("LatentSemanticMapping.framework/Headers/LatentSemanticMapping.h", ["LSMMapGetTypeID"]),
    "corefoundation": ("CoreFoundation.framework/Headers/CFString.h", ["CFStringGetTypeID"]),
}


def command(*args):
    return subprocess.check_output(args, text=True).strip()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cli", required=True, type=lambda x: Path(x).resolve())
    parser.add_argument("--worker", required=True, type=lambda x: Path(x).resolve())
    parser.add_argument("--module", required=True, choices=MODULES)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    sdk = Path(command("xcrun", "--sdk", "macosx", "--show-sdk-path"))
    clang = Path(command("xcrun", "--sdk", "macosx", "clang", "-print-resource-dir"))
    entry, symbols = MODULES[args.module]
    header = (sdk if entry.startswith("usr/include/") else
              sdk / "System/Library/Frameworks") / entry
    if not header.is_file() or not (clang / "include").is_dir():
        parser.error("the installed SDK header or Clang builtin include directory is missing")
    compiler_options = [f"-isystem{clang / 'include'}", "-fblocks"]
    if args.module in {"ldap", "kerberos"}:
        # Apple's legacy SDK headers reference deprecated declarations.
        compiler_options += ["-Wno-deprecated-declarations", f"-isystem{sdk / 'usr/include'}"]
    package = ROOT / "modules" / args.module
    name = f"natigen_{args.module}"
    destination = package / "lib/src/generated/macos/c.g.dart"
    with tempfile.TemporaryDirectory(prefix="natigen-macos-dart-") as temp:
        work = Path(temp)
        shutil.copyfile(package / "pubspec.yaml", work / "pubspec.yaml")
        config = {
            "name": name, "output": "lib/src/generated",
            "facade": {"library": f"lib/{name}.dart"},
            "platforms": {"macos": {
                "driver": "c",
                "headers": [str(header)],
                "sysroot": str(sdk),
                "compiler_options": compiler_options,
                "include": {"functions": symbols},
            }},
        }
        (work / "natigen.json").write_text(json.dumps(config), encoding="utf-8")
        invocation = [str(args.cli), "generate", "--backend", "dart",
                      "--backend-path", str(args.worker), "--config", "natigen.json"]
        subprocess.run(invocation, cwd=work, check=True)
        subprocess.run([*invocation, "--check"], cwd=work, check=True)
        generated = (work / "lib/src/generated/macos/c.g.dart").read_bytes()
        if args.module in {"ldap", "kerberos", "colorsync", "coreservices", "latentsemanticmapping", "openal", "opencl", "pcsc"}:
            # Do not carry detailed vendor SDK documentation into generated bindings.
            generated = b"".join(line for line in generated.splitlines(keepends=True)
                                 if not line.lstrip().startswith(b"///"))
        if bytes(sdk) in generated or bytes(work) in generated:
            raise SystemExit("generator output contains a local absolute path")
        for symbol in symbols:
            if f" {symbol}(".encode() not in generated:
                raise SystemExit(f"generated binding omitted required symbol: {symbol}")
        if args.check:
            if not destination.is_file() or destination.read_bytes() != generated:
                raise SystemExit(f"regeneration differs: {destination.relative_to(ROOT)}")
        else:
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_bytes(generated)


if __name__ == "__main__":
    main()
