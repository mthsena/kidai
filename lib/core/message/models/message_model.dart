import 'message_kind_model.dart';

class MessageModel {
  final int id;
  final MessageKind kind;
  final String text;

  const MessageModel({
    required this.id,
    required this.kind,
    required this.text,
  });
}
