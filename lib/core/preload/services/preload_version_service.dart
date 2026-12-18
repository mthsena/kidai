import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

class PreloadVersionService {
  final ValueNotifier<String> version = ValueNotifier<String>('');

  Future<void> load() async {
    if (version.value.isNotEmpty) {
      return;
    }
    final PackageInfo info = await PackageInfo.fromPlatform();
    version.value = info.version;
  }
}
