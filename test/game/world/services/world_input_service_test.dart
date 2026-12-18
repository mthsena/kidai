import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/character/models/character_animation_model.dart';
import 'package:skooland/game/world/services/world_input_service.dart';

void main() {
  late WorldInputService service;

  setUp(() {
    service = WorldInputService();
  });

  KeyEvent down(LogicalKeyboardKey key, PhysicalKeyboardKey physical) {
    return KeyDownEvent(physicalKey: physical, logicalKey: key, timeStamp: Duration.zero);
  }

  KeyEvent up(LogicalKeyboardKey key, PhysicalKeyboardKey physical) {
    return KeyUpEvent(physicalKey: physical, logicalKey: key, timeStamp: Duration.zero);
  }

  test('teclas de direção movem o direcional da tela', () {
    service.handleKey(down(LogicalKeyboardKey.keyW, PhysicalKeyboardKey.keyW));
    service.handleKey(down(LogicalKeyboardKey.keyD, PhysicalKeyboardKey.keyD));
    expect(service.stick.value.y, 1);
    expect(service.stick.value.x, 1);
    expect(service.stick.value.touching, isFalse);
    service.handleKey(up(LogicalKeyboardKey.keyW, PhysicalKeyboardKey.keyW));
    service.handleKey(up(LogicalKeyboardKey.keyD, PhysicalKeyboardKey.keyD));
    expect(service.stick.value.x, 0);
    expect(service.stick.value.y, 0);
  });

  test('toque e teclado se somam sem passar do limite', () {
    service.setTouchStick(x: 0, y: 0.6);
    service.handleKey(down(LogicalKeyboardKey.arrowUp, PhysicalKeyboardKey.arrowUp));
    expect(service.throttle, 1);
    expect(service.stick.value.touching, isTrue);
  });

  test('Shift alterna a corrida como o botão e mostra o botão pressionado', () {
    expect(service.running.value, isTrue);
    service.handleKey(down(LogicalKeyboardKey.shiftLeft, PhysicalKeyboardKey.shiftLeft));
    expect(service.running.value, isFalse);
    expect(service.runPressed.value, isTrue);
    service.handleKey(
      const KeyRepeatEvent(
        physicalKey: PhysicalKeyboardKey.shiftLeft,
        logicalKey: LogicalKeyboardKey.shiftLeft,
        timeStamp: Duration.zero,
      ),
    );
    expect(service.running.value, isFalse);
    service.handleKey(up(LogicalKeyboardKey.shiftLeft, PhysicalKeyboardKey.shiftLeft));
    expect(service.runPressed.value, isFalse);
    service.pressRun();
    expect(service.running.value, isTrue);
  });

  test('Espaço e números pedem a ação uma vez e ficam pressionados até soltar', () {
    service.handleKey(down(LogicalKeyboardKey.space, PhysicalKeyboardKey.space));
    service.handleKey(down(LogicalKeyboardKey.digit3, PhysicalKeyboardKey.digit3));
    expect(service.pressedActions.value, {CharacterAnimation.jump, CharacterAnimation.dance});
    expect(service.drainActions(), [CharacterAnimation.jump, CharacterAnimation.dance]);
    expect(service.drainActions(), isEmpty);
    service.handleKey(up(LogicalKeyboardKey.space, PhysicalKeyboardKey.space));
    expect(service.pressedActions.value, {CharacterAnimation.dance});
  });

  test('a tecla 1 pede o humor e fica pressionada até soltar', () {
    service.handleKey(down(LogicalKeyboardKey.digit1, PhysicalKeyboardKey.digit1));
    expect(service.moodPressed.value, isTrue);
    expect(service.pressedActions.value, isEmpty);
    service.handleKey(up(LogicalKeyboardKey.digit1, PhysicalKeyboardKey.digit1));
    expect(service.moodPressed.value, isFalse);
  });

  test('o toque nos botões usa a mesma ponte', () {
    service.pressAction(action: CharacterAnimation.jump);
    expect(service.pressedActions.value, {CharacterAnimation.jump});
    service.releaseAction(action: CharacterAnimation.jump);
    expect(service.pressedActions.value, isEmpty);
    expect(service.drainActions(), [CharacterAnimation.jump]);
  });

  test('reset volta ao estado inicial', () {
    service.pressRun();
    service.setTouchStick(x: 1, y: 0);
    service.reset();
    expect(service.running.value, isTrue);
    expect(service.stick.value.x, 0);
  });

  test('botão de ação dupla: tocar pula e segurar alterna a corrida', () {
    service.holdActionButton();
    expect(service.actionHeld.value, isTrue);
    service.tapActionButton();
    expect(service.actionHeld.value, isFalse);
    expect(service.drainActions(), [CharacterAnimation.jump]);
    service.longPressActionButton();
    expect(service.running.value, isFalse);
    expect(service.drainActions(), isEmpty);
    service.releaseActionButton();
    expect(service.actionHeld.value, isFalse);
    service.longPressActionButton();
    expect(service.running.value, isTrue);
  });
}
