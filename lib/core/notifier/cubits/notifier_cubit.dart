import 'package:bloc/bloc.dart';

import '../failures/notifier_failure.dart';
import '../models/notifier_state.dart';

class NotifierCubit<T> extends Cubit<NotifierState<T>> {
  NotifierCubit(
    T initialValue,
  ) : super(NotifierState<T>.initial(initialValue));

  Future<void> notify(Future<T> Function() handler) async {
    try {
      emit(NotifierState<T>.loading(state.value));
      emit(NotifierState<T>.success(await handler()));
    } on NotifierFailure catch (e) {
      emit(NotifierState<T>.failure(state.value, e.message));
    }
  }
}
