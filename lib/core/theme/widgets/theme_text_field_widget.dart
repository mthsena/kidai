import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_sizes_config.dart';
import '../configs/theme_typography_config.dart';

class ThemeTextFieldWidget extends StatelessWidget {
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

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(ThemeSizesConfig.radiusMd)),
      borderSide: BorderSide(color: color, width: ThemeSizesConfig.fieldRim),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasError = errorText.isNotEmpty;
    final Color restColor = valid ? ThemeColorsConfig.grass : ThemeColorsConfig.rim;
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      maxLength: maxLength,
      autocorrect: false,
      enableSuggestions: false,
      style: ThemeTypographyConfig.body,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: ThemeTypographyConfig.caption,
        prefixIcon: Icon(icon, size: ThemeSizesConfig.iconSize, color: ThemeColorsConfig.ink),
        suffixIcon: hasError || valid
            ? Icon(
                hasError ? Icons.error_rounded : Icons.check_circle_rounded,
                size: ThemeSizesConfig.iconSize,
                color: hasError ? ThemeColorsConfig.coral : ThemeColorsConfig.grass,
              )
            : null,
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
