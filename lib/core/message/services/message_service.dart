import 'dart:async';

import 'package:flutter/foundation.dart';

import '../configs/message_config.dart';
import '../models/message_kind_model.dart';
import '../models/message_model.dart';

class MessageService {
  final ValueNotifier<List<MessageModel>> messages = ValueNotifier<List<MessageModel>>(const []);
  final Map<int, Timer> _timers = {};
  int _nextId = 0;

  int info({
    required String text,
  }) {
    return show(kind: MessageKind.info, text: text);
  }

  int success({
    required String text,
  }) {
    return show(kind: MessageKind.success, text: text);
  }

  int error({
    required String text,
  }) {
    return show(kind: MessageKind.error, text: text);
  }

  int celebrate({
    required String text,
  }) {
    return show(kind: MessageKind.celebration, text: text);
  }

  int show({
    required MessageKind kind,
    required String text,
  }) {
    if (text.isEmpty) {
      return MessageConfig.noMessage;
    }
    for (final MessageModel shown in messages.value) {
      if (shown.kind == kind && shown.text == text) {
        _schedule(message: shown);
        return shown.id;
      }
    }
    final MessageModel message = MessageModel(id: _nextId++, kind: kind, text: text);
    final List<MessageModel> next = [message, ...messages.value];
    while (next.length > MessageConfig.maxVisible) {
      final MessageModel removed = next.removeLast();
      _timers.remove(removed.id)?.cancel();
    }
    messages.value = List<MessageModel>.unmodifiable(next);
    _schedule(message: message);
    return message.id;
  }

  void dismiss({
    required int id,
  }) {
    _timers.remove(id)?.cancel();
    if (!messages.value.any((MessageModel message) {
      return message.id == id;
    })) {
      return;
    }
    messages.value = List<MessageModel>.unmodifiable(
      messages.value.where((MessageModel message) {
        return message.id != id;
      }),
    );
  }

  void clear() {
    for (final Timer timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    messages.value = const [];
  }

  void _schedule({
    required MessageModel message,
  }) {
    _timers.remove(message.id)?.cancel();
    _timers[message.id] = Timer(MessageConfig.durationOf(message.kind), () {
      dismiss(id: message.id);
    });
  }
}
