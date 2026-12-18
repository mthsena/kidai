import 'package:material_ui/material_ui.dart';

import 'theme_panel_widget.dart';

class ThemeScrollPanelWidget extends StatelessWidget {
  final Widget child;

  const ThemeScrollPanelWidget({
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ThemePanelWidget(
      child: SingleChildScrollView(
        child: child,
      ),
    );
  }
}
