import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/notifier_cubit.dart';
import '../models/notifier_state.dart';

class NotifierListener<T> extends BlocListener<NotifierCubit<T>, NotifierState<T>> {
  const NotifierListener({
    required NotifierCubit<T> notifier,
    required super.listener,
    super.key,
    super.child,
  }) : super(bloc: notifier);
}
