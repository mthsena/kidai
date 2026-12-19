import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/audio/models/audio_settings_model.dart';
import 'package:skooland/core/settings/configs/settings_config.dart';
import 'package:skooland/core/settings/models/settings_model.dart';
import 'package:skooland/core/settings/models/settings_quality_model.dart';
import 'package:skooland/features/settings/configs/settings_texts_config.dart';
import 'package:skooland/features/settings/models/settings_actions_model.dart';
import 'package:skooland/features/settings/models/settings_tab_model.dart';
import 'package:skooland/features/settings/widgets/settings_panel_widget.dart';

void main() {
  Future<List<String>> pump({
    required WidgetTester tester,
    required bool showTest,
    required Map<String, Object> values,
  }) async {
    final List<String> events = [];
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() {
      return tester.binding.setSurfaceSize(null);
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsPanelWidget(
            settings: SettingsModel.defaults(startLevel: SettingsQuality.medium).withValues(values: values),
            audio: AudioSettingsModel.defaults,
            crowd: 0,
            crowdOptions: const [0, 5],
            showTest: showTest,
            actions: SettingsActionsModel(
              onQuality: (SettingsQuality value) {},
              onResolution: (value) {},
              onShadow: (value) {},
              onFpsLimit: (value) {},
              onGlassBlur: (bool value) {},
              onValue: (String key, Object value) {
                events.add('$key=$value');
              },
              onAudio: (AudioSettingsModel value) {},
              onCrowd: (int value) {},
              onReset: () {},
              onClose: () {
                events.add('close');
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return events;
  }

  Future<void> open({
    required WidgetTester tester,
    required SettingsTab tab,
  }) async {
    await tester.tap(find.text(SettingsTextsConfig.tab(tab)));
    await tester.pumpAndSettle();
  }

  testWidgets('sombras ficam em Efeitos e Mostrar FPS em Interface', (WidgetTester tester) async {
    await pump(tester: tester, showTest: false, values: const {});
    expect(find.text(SettingsTextsConfig.shadows), findsNothing);
    expect(find.text(SettingsTextsConfig.showFps), findsNothing);
    expect(find.text(SettingsTextsConfig.tab(SettingsTab.test)), findsNothing);
    await open(tester: tester, tab: SettingsTab.effects);
    expect(find.text(SettingsTextsConfig.shadows), findsOneWidget);
    await open(tester: tester, tab: SettingsTab.interface);
    await tester.scrollUntilVisible(
      find.text(SettingsTextsConfig.showFps),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text(SettingsTextsConfig.showFps), findsOneWidget);
  });

  testWidgets('o painel de desempenho fica na aba Teste', (WidgetTester tester) async {
    await pump(tester: tester, showTest: true, values: const {});
    await open(tester: tester, tab: SettingsTab.test);
    expect(find.text(SettingsTextsConfig.showPerformance), findsOneWidget);
    expect(find.text(SettingsTextsConfig.crowd), findsOneWidget);
  });

  testWidgets('o tamanho do minimapa só aparece com o minimapa ligado', (WidgetTester tester) async {
    await pump(tester: tester, showTest: false, values: const {});
    await open(tester: tester, tab: SettingsTab.interface);
    expect(find.text(SettingsTextsConfig.minimapSize), findsOneWidget);
    await pump(tester: tester, showTest: false, values: const {SettingsConfig.showMinimapKey: false});
    expect(find.text(SettingsTextsConfig.showMinimap), findsOneWidget);
    expect(find.text(SettingsTextsConfig.minimapSize), findsNothing);
  });

  testWidgets('tocar fora fecha', (WidgetTester tester) async {
    final List<String> events = await pump(tester: tester, showTest: false, values: const {});
    await tester.tapAt(const Offset(20, 360));
    expect(events, ['close']);
  });
}
