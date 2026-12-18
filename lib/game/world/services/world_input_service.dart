import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../character/models/character_animation_model.dart';
import '../models/world_stick_model.dart';

class WorldInputService {
  static const List<LogicalKeyboardKey> forwardKeys = [LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.keyW];
  static const List<LogicalKeyboardKey> backKeys = [LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.keyS];
  static const List<LogicalKeyboardKey> leftKeys = [LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.keyA];
  static const List<LogicalKeyboardKey> rightKeys = [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.keyD];
  static const List<LogicalKeyboardKey> runKeys = [LogicalKeyboardKey.shiftLeft, LogicalKeyboardKey.shiftRight];
  static const List<LogicalKeyboardKey> jumpKeys = [LogicalKeyboardKey.space];
  static const List<LogicalKeyboardKey> moodKeys = [LogicalKeyboardKey.digit1];
  static const List<LogicalKeyboardKey> emoteKeys = [
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.digit6,
    LogicalKeyboardKey.digit7,
    LogicalKeyboardKey.digit8,
    LogicalKeyboardKey.digit9,
  ];
  final ValueNotifier<WorldStickModel> stick = ValueNotifier<WorldStickModel>(WorldStickModel.center);
  final ValueNotifier<bool> running = ValueNotifier<bool>(true);
  final ValueNotifier<bool> runPressed = ValueNotifier<bool>(false);
  final ValueNotifier<bool> actionHeld = ValueNotifier<bool>(false);
  final ValueNotifier<bool> moodPressed = ValueNotifier<bool>(false);
  final ValueNotifier<Set<CharacterAnimation>> pressedActions = ValueNotifier<Set<CharacterAnimation>>({});
  final Set<LogicalKeyboardKey> _keys = {};
  final List<CharacterAnimation> _queue = [];
  double _touchX = 0;
  double _touchY = 0;
  bool _attached = false;

  double get turn {
    return stick.value.x;
  }

  double get throttle {
    return stick.value.y;
  }

  void attachKeyboard() {
    if (_attached) {
      return;
    }
    _attached = true;
    HardwareKeyboard.instance.addHandler(handleKey);
  }

  void detachKeyboard() {
    if (!_attached) {
      return;
    }
    _attached = false;
    HardwareKeyboard.instance.removeHandler(handleKey);
  }

  bool handleKey(KeyEvent event) {
    final LogicalKeyboardKey key = event.logicalKey;
    if (event is KeyRepeatEvent) {
      return false;
    }
    final bool down = event is KeyDownEvent;
    if (down) {
      _keys.add(key);
    } else {
      _keys.remove(key);
    }
    if (runKeys.contains(key)) {
      if (down) {
        pressRun();
      } else {
        releaseRun();
      }
      return false;
    }
    if (moodKeys.contains(key)) {
      moodPressed.value = down;
      return false;
    }
    if (_isActionKey(key: key)) {
      final CharacterAnimation action = _actionOf(key: key);
      if (down) {
        pressAction(action: action);
      } else {
        releaseAction(action: action);
      }
      return false;
    }
    _publishStick();
    return false;
  }

  void setTouchStick({
    required double x,
    required double y,
  }) {
    _touchX = x;
    _touchY = y;
    _publishStick();
  }

  void pressRun() {
    running.value = !running.value;
    runPressed.value = true;
  }

  void releaseRun() {
    runPressed.value = false;
  }

  void holdActionButton() {
    actionHeld.value = true;
  }

  void tapActionButton() {
    actionHeld.value = false;
    _queue.add(CharacterAnimation.jump);
  }

  void longPressActionButton() {
    actionHeld.value = true;
    running.value = !running.value;
  }

  void releaseActionButton() {
    actionHeld.value = false;
  }

  void pressAction({
    required CharacterAnimation action,
  }) {
    _queue.add(action);
    pressedActions.value = {...pressedActions.value, action};
  }

  void releaseAction({
    required CharacterAnimation action,
  }) {
    if (!pressedActions.value.contains(action)) {
      return;
    }
    pressedActions.value = {...pressedActions.value}..remove(action);
  }

  List<CharacterAnimation> drainActions() {
    if (_queue.isEmpty) {
      return const [];
    }
    final List<CharacterAnimation> actions = List<CharacterAnimation>.of(_queue);
    _queue.clear();
    return actions;
  }

  void reset() {
    detachKeyboard();
    _keys.clear();
    _queue.clear();
    _touchX = 0;
    _touchY = 0;
    stick.value = WorldStickModel.center;
    running.value = true;
    runPressed.value = false;
    actionHeld.value = false;
    moodPressed.value = false;
    pressedActions.value = {};
  }

  bool _isActionKey({
    required LogicalKeyboardKey key,
  }) {
    final int index = emoteKeys.indexOf(key);
    return jumpKeys.contains(key) || (index >= 0 && index < CharacterAnimation.emotes.length);
  }

  CharacterAnimation _actionOf({
    required LogicalKeyboardKey key,
  }) {
    if (jumpKeys.contains(key)) {
      return CharacterAnimation.jump;
    }
    return CharacterAnimation.emotes[emoteKeys.indexOf(key)];
  }

  void _publishStick() {
    final double keyboardX = _axis(positive: rightKeys, negative: leftKeys);
    final double keyboardY = _axis(positive: forwardKeys, negative: backKeys);
    final bool touching = _touchX != 0 || _touchY != 0;
    final WorldStickModel next = WorldStickModel(
      x: (_touchX + keyboardX).clamp(-1, 1).toDouble(),
      y: (_touchY + keyboardY).clamp(-1, 1).toDouble(),
      touching: touching,
    );
    final WorldStickModel current = stick.value;
    if (current.x == next.x && current.y == next.y && current.touching == next.touching) {
      return;
    }
    stick.value = next;
  }

  double _axis({
    required List<LogicalKeyboardKey> positive,
    required List<LogicalKeyboardKey> negative,
  }) {
    final double positiveValue = positive.any(_keys.contains) ? 1 : 0;
    final double negativeValue = negative.any(_keys.contains) ? 1 : 0;
    return positiveValue - negativeValue;
  }
}
