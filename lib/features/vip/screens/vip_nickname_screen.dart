import 'package:material_ui/material_ui.dart';

import '../../../core/audio/models/audio_effect_model.dart';
import '../../../core/audio/services/audio_service.dart';
import '../../../core/clock/services/clock_service.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/models/notifier_state.dart';
import '../../../core/notifier/widgets/notifier_listener.dart';
import '../../auth/models/auth_account_model.dart';
import '../../auth/services/auth_field_service.dart';
import '../../auth/services/auth_vip_service.dart';
import '../configs/vip_texts_config.dart';
import '../cubits/vip_nickname_change_cubit.dart';
import '../services/vip_date_service.dart';
import '../widgets/vip_nickname_panel_widget.dart';
import '../widgets/vip_page_widget.dart';

class VipNicknameScreen extends StatefulWidget {
  final AuthAccountModel account;

  const VipNicknameScreen({
    required this.account,
    super.key,
  });

  @override
  State<VipNicknameScreen> createState() {
    return _VipNicknameScreenState();
  }
}

class _VipNicknameScreenState extends State<VipNicknameScreen> {
  final LogService _logService = injection.get<LogService>();
  final AudioService _audioService = injection.get<AudioService>();
  final ClockService _clockService = injection.get<ClockService>();
  final AuthVipService _vipService = injection.get<AuthVipService>();
  final AuthFieldService _fieldService = injection.get<AuthFieldService>();
  final VipDateService _dateService = injection.get<VipDateService>();
  final VipNicknameChangeCubit _nicknameCubit = injection.get<VipNicknameChangeCubit>();
  final TextEditingController _controller = TextEditingController();
  late AuthAccountModel _account = widget.account;
  bool _busy = false;
  String _message = '';
  String _error = '';

  @override
  void initState() {
    super.initState();
    _logService.send('vip_nickname_opened');
  }

  @override
  void dispose() {
    _controller.dispose();
    _nicknameCubit.close();
    super.dispose();
  }

  void _changeText(String value) {
    setState(() {
      _error = value.isEmpty ? '' : _fieldService.nicknameError(nickname: value);
      _message = '';
    });
  }

  void _submit() {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
      _message = '';
    });
    _nicknameCubit.change(email: _account.email, nickname: _controller.text);
  }

  void _onChanged(BuildContext context, NotifierState<AuthAccountModel> state) {
    if (state.status.isPending) {
      return;
    }
    setState(() {
      _busy = false;
      _message = state.status.isFailure ? state.message : VipTextsConfig.nicknameChanged;
      if (state.status.isSuccess) {
        _audioService.effect(effect: AudioEffect.success);
        _account = state.value;
        _controller.clear();
        _error = '';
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

  @override
  Widget build(BuildContext context) {
    final bool canChange = _vipService.canChangeNickname(account: _account, now: _clockService.now());
    final String info = canChange
        ? VipTextsConfig.nicknameRule
        : '${VipTextsConfig.nicknameNext} ${_dateService.format(date: _vipService.nextNicknameChange(account: _account))}.';
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: _onPop,
      child: NotifierListener<AuthAccountModel>(
        notifier: _nicknameCubit,
        listener: _onChanged,
        child: VipPageWidget(
          onBack: _close,
          child: VipNicknamePanelWidget(
            currentNickname: _account.nickname,
            canChange: canChange,
            info: info,
            controller: _controller,
            error: _error,
            message: _message,
            busy: _busy,
            onChanged: _changeText,
            onSubmit: _submit,
          ),
        ),
      ),
    );
  }
}
