import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/features/animation_review/configs/animation_review_texts_config.dart';
import 'package:skooland/features/animation_review/widgets/animation_review_panel_widget.dart';
import 'package:skooland/game/character/configs/character_texts_config.dart';
import 'package:skooland/game/character/models/character_animation_model.dart';
import 'package:skooland/game/character/models/character_skin_model.dart';

void main() {
  testWidgets('troca skin, animação, pausa, repete e velocidade', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final List<String> events = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 440,
              child: AnimationReviewPanelWidget(
                skin: CharacterSkin.girl02,
                skinIndex: 6,
                skinCount: 7,
                animation: CharacterAnimation.walk,
                paused: false,
                speed: 1,
                onPrevious: () {
                  events.add('previous');
                },
                onNext: () {
                  events.add('next');
                },
                onAnimation: (CharacterAnimation animation) {
                  events.add(animation.clipName);
                },
                onTogglePause: () {
                  events.add('pause');
                },
                onReplay: () {
                  events.add('replay');
                },
                onSpeed: (double speed) {
                  events.add('speed=$speed');
                },
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('${CharacterTextsConfig.girl} 02 · ${CharacterSkin.girl02.label}'), findsOneWidget);
    expect(find.text('girl_02 · 7/7'), findsOneWidget);
    for (final CharacterAnimation animation in CharacterAnimation.values) {
      expect(find.text(animation.label), findsOneWidget);
    }
    await tester.tap(find.bySemanticsLabel(AnimationReviewTextsConfig.next));
    await tester.tap(find.bySemanticsLabel(AnimationReviewTextsConfig.previous));
    await tester.tap(find.text(CharacterTextsConfig.dance));
    await tester.ensureVisible(find.bySemanticsLabel(AnimationReviewTextsConfig.pause));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(AnimationReviewTextsConfig.pause));
    await tester.ensureVisible(find.bySemanticsLabel(AnimationReviewTextsConfig.replay));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(AnimationReviewTextsConfig.replay));
    await tester.ensureVisible(find.text('0,25x'));
    await tester.pump();
    await tester.tap(find.text('0,25x'));
    expect(events, ['next', 'previous', 'dance', 'pause', 'replay', 'speed=0.25']);
  });
}
