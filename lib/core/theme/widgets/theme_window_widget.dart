import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_sizes_config.dart';
import '../configs/theme_typography_config.dart';
import 'theme_scroll_panel_widget.dart';

class ThemeWindowWidget extends StatelessWidget {
  final String title;
  final String closeLabel;
  final VoidCallback onClose;
  final List<Widget> tabs;
  final double bodyHeight;
  final Widget body;
  final List<Widget> actions;

  const ThemeWindowWidget({
    required this.title,
    required this.closeLabel,
    required this.onClose,
    required this.tabs,
    required this.bodyHeight,
    required this.body,
    required this.actions,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          label: closeLabel,
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: const ColoredBox(color: ThemeColorsConfig.veil),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(
              ThemeSizesConfig.spaceXl,
            ).add(EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom)),
            child: Center(
              child: SizedBox(
                width: ThemeSizesConfig.windowWidth,
                child: Material(
                  type: MaterialType.transparency,
                  child: ThemeScrollPanelWidget(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: ThemeSizesConfig.spaceLg,
                      children: [
                        Semantics(
                          header: true,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(title, style: ThemeTypographyConfig.title, maxLines: 1),
                          ),
                        ),
                        if (tabs.isNotEmpty) ...[
                          Row(
                            spacing: ThemeSizesConfig.spaceSm,
                            children: [
                              for (final Widget tab in tabs) Expanded(child: tab),
                            ],
                          ),
                        ],
                        if (bodyHeight > 0) ...[
                          SizedBox(height: bodyHeight, child: body),
                        ],
                        Row(
                          spacing: ThemeSizesConfig.spaceMd,
                          children: [
                            for (final Widget action in actions) Expanded(child: action),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
