import 'package:flutter/widgets.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../core/theme/configs/theme_config.dart';

class WorldSceneLoadingWidget extends StatelessWidget {
  const WorldSceneLoadingWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: ThemeConfig.sceneLoadingColor,
      child: Skeletonizer.zone(
        child: SizedBox.expand(
          child: Bone(
            width: double.infinity,
            height: double.infinity,
          ),
        ),
      ),
    );
  }
}
