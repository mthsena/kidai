import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_icons_config.dart';
import '../configs/theme_sizes_config.dart';
import '../configs/theme_texts_config.dart';
import '../configs/theme_typography_config.dart';

class ThemeTextFieldWidget extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final TextInputType keyboardType;
  final bool valid;
  final int maxLength;
  final String errorText;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  const ThemeTextFieldWidget({
    required this.controller,
    required this.label,
    required this.icon,
    required this.obscure,
    required this.keyboardType,
    required this.valid,
    required this.maxLength,
    required this.errorText,
    required this.onChanged,
    required this.onSubmitted,
    super.key,
  });

  @override
  State<ThemeTextFieldWidget> createState() {
    return _ThemeTextFieldWidgetState();
  }
}

class _ThemeTextFieldWidgetState extends State<ThemeTextFieldWidget> {
  bool _revealed = false;

  void _toggleReveal() {
    setState(() {
      _revealed = !_revealed;
    });
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(ThemeSizesConfig.radiusMd)),
      borderSide: BorderSide(color: color, width: ThemeSizesConfig.fieldRim),
    );
  }

  Widget _status({
    required bool hasError,
  }) {
    return Icon(
      hasError ? ThemeIconsConfig.circleAlert : ThemeIconsConfig.circleCheck,
      size: ThemeSizesConfig.iconSize,
      color: hasError ? ThemeColorsConfig.coral : ThemeColorsConfig.grass,
    );
  }

  Widget _suffix({
    required bool hasError,
  }) {
    final bool showStatus = hasError || widget.valid;
    return Padding(
      padding: const EdgeInsets.only(right: ThemeSizesConfig.spaceXs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: _revealed ? ThemeTextsConfig.hidePassword : ThemeTextsConfig.showPassword,
            onPressed: _toggleReveal,
            icon: Icon(
              _revealed ? ThemeIconsConfig.eyeOff : ThemeIconsConfig.eye,
              size: ThemeSizesConfig.iconSize,
              color: ThemeColorsConfig.ink,
            ),
          ),
          if (showStatus) ...[
            Padding(
              padding: const EdgeInsets.only(right: ThemeSizesConfig.spaceSm),
              child: _status(hasError: hasError),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String errorText = widget.errorText;
    final bool valid = widget.valid;
    final bool hasError = errorText.isNotEmpty;
    final Color restColor = valid ? ThemeColorsConfig.grass : ThemeColorsConfig.rim;
    return TextField(
      controller: widget.controller,
      obscureText: widget.obscure && !_revealed,
      keyboardType: widget.keyboardType,
      maxLength: widget.maxLength,
      autocorrect: false,
      enableSuggestions: false,
      style: ThemeTypographyConfig.body,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: ThemeTypographyConfig.caption,
        prefixIcon: Icon(widget.icon, size: ThemeSizesConfig.iconSize, color: ThemeColorsConfig.ink),
        suffixIcon: widget.obscure
            ? _suffix(hasError: hasError)
            : (hasError || valid ? _status(hasError: hasError) : null),
        errorText: hasError ? errorText : null,
        errorStyle: ThemeTypographyConfig.caption.copyWith(color: ThemeColorsConfig.ink),
        counterText: '',
        filled: true,
        fillColor: ThemeColorsConfig.surface,
        enabledBorder: _border(restColor),
        focusedBorder: _border(valid ? ThemeColorsConfig.grass : ThemeColorsConfig.secondary),
        disabledBorder: _border(ThemeColorsConfig.disabled),
        errorBorder: _border(ThemeColorsConfig.coral),
        focusedErrorBorder: _border(ThemeColorsConfig.coral),
      ),
    );
  }
}
