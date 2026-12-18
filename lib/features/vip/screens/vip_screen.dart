import 'package:material_ui/material_ui.dart';

import '../../../core/audio/models/audio_effect_model.dart';
import '../../../core/audio/services/audio_service.dart';
import '../../../core/clock/services/clock_service.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/models/notifier_state.dart';
import '../../../core/notifier/widgets/notifier_listener.dart';
import '../../auth/models/auth_account_model.dart';
import '../../auth/services/auth_vip_service.dart';
import '../cubits/vip_activate_cubit.dart';
import '../cubits/vip_cancel_cubit.dart';
import '../services/vip_date_service.dart';
import '../widgets/vip_offer_panel_widget.dart';
import '../widgets/vip_page_widget.dart';
import '../widgets/vip_status_panel_widget.dart';

class VipScreen extends StatefulWidget {
  final AuthAccountModel account;

  const VipScreen({
    required this.account,
    super.key,
  });

  @override
  State<VipScreen> createState() {
    return _VipScreenState();
  }
}

class _VipScreenState extends State<VipScreen> {
  final LogService _logService = injection.get<LogService>();
  final AudioService _audioService = injection.get<AudioService>();
  final ClockService _clockService = injection.get<ClockService>();
  final AuthVipService _vipService = injection.get<AuthVipService>();
  final VipDateService _dateService = injection.get<VipDateService>();
  final VipActivateCubit _activateCubit = injection.get<VipActivateCubit>();
  final VipCancelCubit _cancelCubit = injection.get<VipCancelCubit>();
  late AuthAccountModel _account = widget.account;
  bool _guardianStep = false;
  bool _busy = false;
  String _message = '';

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
      _message = '';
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
      _message = '';
    });
    _activateCubit.activate(email: _account.email);
  }

  void _cancel() {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
      _message = '';
    });
    _cancelCubit.cancel(email: _account.email);
  }

  void _onChanged(BuildContext context, NotifierState<AuthAccountModel> state) {
    if (state.status.isPending) {
      return;
    }
    setState(() {
      _busy = false;
      _guardianStep = false;
      _message = state.status.isFailure ? state.message : '';
      if (state.status.isSuccess) {
        _audioService.effect(effect: AudioEffect.success);
        _account = state.value;
      }
    });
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

  Widget _buildPanel() {
    final DateTime now = _clockService.now();
    if (!_vipService.isActive(account: _account, now: now)) {
      return VipOfferPanelWidget(
        guardianStep: _guardianStep,
        message: _message,
        busy: _busy,
        onSubscribe: _askGuardian,
        onGuardianConfirm: _activate,
        onGuardianBack: _closeGuardian,
      );
    }
    return VipStatusPanelWidget(
      renews: _account.vipRenews,
      daysLeft: _vipService.daysLeft(account: _account, now: now),
      untilText: _dateService.format(date: _account.vipUntil),
      message: _message,
      busy: _busy,
      onCancel: _cancel,
      onRenew: _activate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: _onPop,
      child: NotifierListener<AuthAccountModel>(
        notifier: _activateCubit,
        listener: _onChanged,
        child: NotifierListener<AuthAccountModel>(
          notifier: _cancelCubit,
          listener: _onChanged,
          child: VipPageWidget(onBack: _close, child: _buildPanel()),
        ),
      ),
    );
  }
}
