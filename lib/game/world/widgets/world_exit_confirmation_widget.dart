import 'package:material_ui/material_ui.dart';

import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_window_widget.dart';
import '../configs/world_texts_config.dart';

class WorldExitConfirmationWidget extends StatelessWidget {
  const WorldExitConfirmationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemeWindowWidget(
      title: WorldTextsConfig.exitQuestion,
      closeLabel: WorldTextsConfig.exitNo,
      onClose: () {
        Navigator.of(context).pop(false);
      },
      tabs: const [],
      bodyHeight: 0,
      body: const SizedBox.shrink(),
      actions: [
        ThemeButtonWidget(
          label: WorldTextsConfig.exitNo,
          variant: ThemeButtonVariant.neutral,
          enabled: true,
          busy: false,
          onPressed: () {
            Navigator.of(context).pop(false);
          },
        ),
        ThemeButtonWidget(
          label: WorldTextsConfig.exitYes,
          variant: ThemeButtonVariant.primary,
          enabled: true,
          busy: false,
          onPressed: () {
            Navigator.of(context).pop(true);
          },
        ),
      ],
    );
  }
}
