import '../configs/preload_config.dart';
import '../configs/preload_texts_config.dart';
import 'preload_message_service.dart';

class PreloadCycleService {
  int _index = 0;

  ({String background, PreloadMessageService messages}) next() {
    final int index = _index++;
    return (
      background: PreloadConfig.backgrounds[index % PreloadConfig.backgrounds.length],
      messages: PreloadMessageService(messages: PreloadTextsConfig.messages, initialIndex: index),
    );
  }
}
