import 'package:material_ui/material_ui.dart';

final class StyleGuideSwatchModel {
  final String name;
  final Color color;

  const StyleGuideSwatchModel({
    required this.name,
    required this.color,
  });

  String get hex {
    return '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
  }
}
