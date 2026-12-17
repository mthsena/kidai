import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/notifier_cubit.dart';
import '../models/notifier_state.dart';

class NotifierBuilder<T> extends BlocBuilderBase<NotifierCubit<T>, NotifierState<T>> {
  const NotifierBuilder({
    super.key,
    required NotifierCubit<T> notifier,
    required this.builder,
  }) : super(bloc: notifier);

  final Widget Function(BuildContext, NotifierState<T> state) builder;

  @override
  Widget build(BuildContext context, NotifierState<T> state) {
    return builder(context, state);
  }
}
