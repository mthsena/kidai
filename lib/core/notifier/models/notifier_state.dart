enum NotifierStatus {
  initial,
  loading,
  failure,
  success;

  bool get isInitial {
    return this == NotifierStatus.initial;
  }

  bool get isLoading {
    return this == NotifierStatus.loading;
  }

  bool get isPending {
    return this == NotifierStatus.initial || this == NotifierStatus.loading;
  }

  bool get isFailure {
    return this == NotifierStatus.failure;
  }

  bool get isSuccess {
    return this == NotifierStatus.success;
  }
}

final class NotifierState<T> {
  const NotifierState._({
    required this.status,
    required this.message,
    required this.value,
  });

  final NotifierStatus status;
  final String message;
  final T value;

  factory NotifierState.initial(T value, [String message = '']) {
    return NotifierState._(
      status: NotifierStatus.initial,
      message: message,
      value: value,
    );
  }

  factory NotifierState.loading(T value, [String message = '']) {
    return NotifierState._(
      status: NotifierStatus.loading,
      message: message,
      value: value,
    );
  }

  factory NotifierState.failure(T value, [String message = '']) {
    return NotifierState._(
      status: NotifierStatus.failure,
      message: message,
      value: value,
    );
  }

  factory NotifierState.success(T value, [String message = '']) {
    return NotifierState._(
      status: NotifierStatus.success,
      message: message,
      value: value,
    );
  }
}
