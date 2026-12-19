import 'package:material_ui/material_ui.dart';

import '../../../core/audio/models/audio_effect_model.dart';
import '../../../core/audio/services/audio_service.dart';
import '../../../core/clock/services/clock_service.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/message/services/message_service.dart';
import '../../../core/notifier/models/notifier_state.dart';
import '../../../core/notifier/widgets/notifier_listener.dart';
import '../../auth/models/auth_account_model.dart';
import '../../auth/services/auth_vip_service.dart';
import '../configs/vip_texts_config.dart';
import '../cubits/vip_activate_cubit.dart';
import '../cubits/vip_cancel_cubit.dart';
import '../services/vip_date_service.dart';
import 'vip_offer_window_widget.dart';
import 'vip_status_window_widget.dart';

class VipWindowWidget extends StatefulWidget {
  final AuthAccountModel account;

  const VipWindowWidget({
    required this.account,
    super.key,
  });

  @override
  State<VipWindowWidget> createState() {
    return _VipWindowWidgetState();
  }
}

class _VipWindowWidgetState extends State<VipWindowWidget> {
  final LogService _logService = injection.get<LogService>();
  final AudioService _audioService = injection.get<AudioService>();
  final ClockService _clockService = injection.get<ClockService>();
  final AuthVipService _vipService = injection.get<AuthVipService>();
  final VipDateService _dateService = injection.get<VipDateService>();
  final VipActivateCubit _activateCubit = injection.get<VipActivateCubit>();
  final VipCancelCubit _cancelCubit = injection.get<VipCancelCubit>();
  final MessageService _messageService = injection.get<MessageService>();
  late AuthAccountModel _account = widget.account;
  bool _guardianStep = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _logService.send('vip_opened');
  }

  @override
  void dispose() {
    _activateCubit.close();
    _cancelCubit.close();
    super.dispose();
  }

  void _askGuardian() {
    setState(() {
      _guardianStep = true;
    });
  }

  void _closeGuardian() {
    setState(() {
      _guardianStep = false;
    });
  }

  void _activate() {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
    });
    _activateCubit.activate(email: _account.email);
  }

  void _cancel() {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
    });
    _cancelCubit.cancel(email: _account.email);
  }

  void _onActivated(BuildContext context, NotifierState<AuthAccountModel> state) {
    final bool wasActive = _vipService.isActive(account: _account, now: _clockService.now());
    _finish(state: state, success: wasActive ? VipTextsConfig.renewed : VipTextsConfig.activated);
  }

  void _onCanceled(BuildContext context, NotifierState<AuthAccountModel> state) {
    _finish(state: state, success: VipTextsConfig.canceled);
  }

  void _finish({
    required NotifierState<AuthAccountModel> state,
    required String success,
  }) {
    if (state.status.isPending) {
      return;
    }
    setState(() {
      _busy = false;
      _guardianStep = false;
      if (state.status.isSuccess) {
        _account = state.value;
      }
    });
    if (!state.status.isSuccess) {
      _messageService.error(text: state.message);
      return;
    }
    _audioService.effect(effect: AudioEffect.success);
    _messageService.success(text: success);
  }

  void _close() {
    Navigator.of(context).pop(_account);
  }

  void _onPop(bool didPop, Object? result) {
    if (didPop) {
      return;
    }
    _close();
  }

  Widget _buildWindow() {
    final DateTime now = _clockService.now();
    if (!_vipService.isActive(account: _account, now: now)) {
      return VipOfferWindowWidget(
        guardianStep: _guardianStep,
        busy: _busy,
        onSubscribe: _askGuardian,
        onGuardianConfirm: _activate,
        onGuardianBack: _closeGuardian,
        onClose: _close,
      );
    }
    return VipStatusWindowWidget(
      renews: _account.vipRenews,
      daysLeft: _vipService.daysLeft(account: _account, now: now),
      untilText: _dateService.format(date: _account.vipUntil),
      busy: _busy,
      onCancel: _cancel,
      onRenew: _activate,
      onClose: _close,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: _onPop,
      child: NotifierListener<AuthAccountModel>(
        notifier: _activateCubit,
        listener: _onActivated,
        child: NotifierListener<AuthAccountModel>(
          notifier: _cancelCubit,
          listener: _onCanceled,
          child: _buildWindow(),
        ),
      ),
    );
  }
}
