import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../theme/configs/theme_sizes_config.dart';
import '../../theme/widgets/theme_message_widget.dart';
import '../configs/message_config.dart';
import '../configs/message_texts_config.dart';
import '../models/message_model.dart';
import '../services/message_service.dart';

class MessageHostWidget extends StatefulWidget {
  final MessageService service;

  const MessageHostWidget({
    required this.service,
    super.key,
  });

  @override
  State<MessageHostWidget> createState() {
    return _MessageHostWidgetState();
  }
}

class _MessageHostWidgetState extends State<MessageHostWidget> {
  late List<MessageModel> _shown = widget.service.messages.value;
  final Set<int> _leaving = {};
  final Map<int, Timer> _leaveTimers = {};

  @override
  void initState() {
    super.initState();
    widget.service.messages.addListener(_sync);
  }

  @override
  void dispose() {
    widget.service.messages.removeListener(_sync);
    for (final Timer timer in _leaveTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  void _sync() {
    final List<MessageModel> next = widget.service.messages.value;
    final Set<int> ids = next.map((MessageModel message) {
      return message.id;
    }).toSet();
    final List<MessageModel> merged = [...next];
    for (int index = 0; index < _shown.length; index++) {
      final MessageModel old = _shown[index];
      if (ids.contains(old.id)) {
        continue;
      }
      merged.insert(index < merged.length ? index : merged.length, old);
      _leave(id: old.id);
    }
    setState(() {
      _shown = merged;
    });
  }

  void _leave({
    required int id,
  }) {
    if (_leaving.contains(id)) {
      return;
    }
    _leaving.add(id);
    _leaveTimers[id] = Timer(ThemeSizesConfig.motionShort, () {
      _leaveTimers.remove(id);
      if (!mounted) {
        return;
      }
      setState(() {
        _leaving.remove(id);
        _shown = _shown.where((MessageModel message) {
          return message.id != id;
        }).toList();
      });
    });
  }

  void _swiped({
    required int id,
  }) {
    setState(() {
      _shown = _shown.where((MessageModel message) {
        return message.id != id;
      }).toList();
    });
    widget.service.dismiss(id: id);
  }

  Widget _buildMessage(MessageModel message) {
    final bool leaving = _leaving.contains(message.id);
    return Dismissible(
      key: ValueKey<int>(message.id),
      direction: DismissDirection.up,
      onDismissed: (DismissDirection direction) {
        _swiped(id: message.id);
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: ThemeSizesConfig.motionMedium,
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double value, Widget? child) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, (1 - value) * -ThemeSizesConfig.spaceXl),
              child: child,
            ),
          );
        },
        child: AnimatedSlide(
          offset: leaving ? const Offset(0, MessageConfig.leaveOffset) : Offset.zero,
          duration: ThemeSizesConfig.motionShort,
          child: AnimatedOpacity(
            opacity: leaving ? 0 : 1,
            duration: ThemeSizesConfig.motionShort,
            child: ThemeMessageWidget(
              icon: MessageConfig.iconOf(message.kind),
              color: MessageConfig.colorOf(message.kind),
              text: message.text,
              closeLabel: MessageTextsConfig.close,
              onClose: () {
                widget.service.dismiss(id: message.id);
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_shown.isEmpty) {
      return const SizedBox.shrink();
    }
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: ThemeSizesConfig.spaceMd),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ThemeSizesConfig.messageMaxWidth),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: ThemeSizesConfig.spaceSm,
                children: [
                  for (final MessageModel message in _shown) _buildMessage(message),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
