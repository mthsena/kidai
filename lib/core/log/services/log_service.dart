import 'package:logger/web.dart';

class LogService {
  final Logger _logger = Logger();

  void send(String message) {
    _logger.d(message);
  }
}
