import '../../../core/settings/models/settings_fps_limit_model.dart';
import '../../../core/settings/models/settings_hud_anchor_model.dart';
import '../../../core/settings/models/settings_hud_axis_model.dart';
import '../../../core/settings/models/settings_hud_side_model.dart';
import '../../../core/settings/models/settings_quality_model.dart';
import '../../../core/settings/models/settings_resolution_model.dart';
import '../../../core/settings/models/settings_shadow_model.dart';
import '../models/settings_tab_model.dart';

abstract final class SettingsTextsConfig {
  static const String title = 'Configurações';
  static const String open = 'Configurações';
  static const String close = 'Fechar';
  static const String reset = 'Restaurar padrão';
  static const String quality = 'Qualidade gráfica';
  static const String qualityHint = 'Automática ajusta pelo desempenho do aparelho';
  static const String resolution = 'Resolução 3D';
  static const String resolutionHint = 'Vale na próxima vez que o 3D abrir';
  static const String shadows = 'Sombras';
  static const String fpsLimit = 'Limite de FPS';
  static const String brightness = 'Brilho';
  static const String showFps = 'Mostrar FPS';
  static const String showPerformance = 'Painel de desempenho';
  static const String outlines = 'Contornos';
  static const String fog = 'Neblina';
  static const String glassBlur = 'Desfoque do vidro';
  static const String glassTransparency = 'Transparência do vidro';
  static const String master = 'Volume geral';
  static const String music = 'Música';
  static const String effects = 'Efeitos';
  static const String ambience = 'Ambiente';
  static const String controlsTransparency = 'Transparência dos controles';
  static const String hudTransparency = 'Transparência do HUD';
  static const String showMinimap = 'Mostrar minimapa';
  static const String minimapSize = 'Tamanho do minimapa';
  static const String showClock = 'Mostrar relógio';
  static const String cardSide = 'Lado do card do personagem';
  static const String cardSideHint = 'O minimapa fica no lado oposto';
  static const String statusAnchor = 'Posição dos status';
  static const String statusAxis = 'Direção dos status';
  static const String menusAnchor = 'Posição dos menus';
  static const String menusAxis = 'Direção dos menus';
  static const String crowd = 'Personagens de teste';

  static String tab(SettingsTab tab) {
    switch (tab) {
      case SettingsTab.video:
        return 'Vídeo';
      case SettingsTab.effects:
        return 'Efeitos';
      case SettingsTab.sound:
        return 'Som';
      case SettingsTab.interface:
        return 'Interface';
      case SettingsTab.test:
        return 'Teste';
    }
  }

  static String qualityOf(SettingsQuality quality) {
    switch (quality) {
      case SettingsQuality.automatic:
        return 'Automática';
      case SettingsQuality.low:
        return 'Baixa';
      case SettingsQuality.medium:
        return 'Média';
      case SettingsQuality.high:
        return 'Alta';
      case SettingsQuality.maximum:
        return 'Máxima';
      case SettingsQuality.custom:
        return 'Personalizada';
    }
  }

  static String automaticHint(SettingsQuality level) {
    return 'Automática: nível ${qualityOf(level)}';
  }

  static String resolutionOf(SettingsResolution resolution) {
    if (resolution == SettingsResolution.native) {
      return 'Nativa';
    }
    return '${resolution.height.round()}p';
  }

  static String shadowOf(SettingsShadow shadow) {
    switch (shadow) {
      case SettingsShadow.off:
        return 'Desligadas';
      case SettingsShadow.simple:
        return 'Simples';
      case SettingsShadow.soft:
        return 'Suaves';
    }
  }

  static String fpsLimitOf(SettingsFpsLimit limit) {
    if (limit == SettingsFpsLimit.unlimited) {
      return 'Sem limite';
    }
    return '${limit.fps} FPS';
  }

  static String sideOf(SettingsHudSide side) {
    switch (side) {
      case SettingsHudSide.left:
        return 'Esquerda';
      case SettingsHudSide.right:
        return 'Direita';
    }
  }

  static String anchorOf(SettingsHudAnchor anchor) {
    switch (anchor) {
      case SettingsHudAnchor.card:
        return 'Abaixo do card';
      case SettingsHudAnchor.minimap:
        return 'Abaixo do minimapa';
    }
  }

  static String axisOf(SettingsHudAxis axis) {
    switch (axis) {
      case SettingsHudAxis.horizontal:
        return 'Horizontal';
      case SettingsHudAxis.vertical:
        return 'Vertical';
    }
  }

  static String crowdOf(int count) {
    return '$count';
  }

  static String fpsCounter(int fps) {
    return '$fps FPS';
  }
}
