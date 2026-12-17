class NotifierFailure implements Exception {
  final String message;
  final StackTrace stackTrace;

  const NotifierFailure([
    this.message = '',
    this.stackTrace = StackTrace.empty,
  ]);

  @override
  String toString() {
    return message;
  }
}
