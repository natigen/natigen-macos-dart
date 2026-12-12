import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets ||
        input.config.code.targetOS != OS.macOS) {
      return;
    }
    output.assets.code.add(
      CodeAsset(
        package: 'natigen_latentsemanticmapping',
        name: 'src/generated/macos/c.g.dart',
        linkMode: DynamicLoadingSystem(
          Uri.file(
            '/System/Library/Frameworks/LatentSemanticMapping.framework/LatentSemanticMapping',
          ),
        ),
      ),
    );
  });
}
