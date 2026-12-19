import 'package:material_ui/material_ui.dart';

import '../../../core/audio/models/audio_effect_model.dart';
import '../../../core/audio/services/audio_service.dart';
import '../../../core/clock/services/clock_service.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/message/services/message_service.dart';
import '../../../core/notifier/models/notifier_state.dart';
import '../../../core/notifier/widgets/notifier_listener.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_text_field_widget.dart';
import '../../../core/theme/widgets/theme_window_widget.dart';
import '../../auth/configs/auth_config.dart';
import '../../auth/models/auth_account_model.dart';
import '../../auth/services/auth_field_service.dart';
import '../../auth/services/auth_vip_service.dart';
import '../configs/vip_texts_config.dart';
import '../cubits/vip_nickname_change_cubit.dart';
import '../services/vip_date_service.dart';

class VipNicknameWindowWidget extends StatefulWidget {
  final AuthAccountModel account;

  const VipNicknameWindowWidget({
    required this.account,
    super.key,
  });

  @override
  State<VipNicknameWindowWidget> createState() {
    return _VipNicknameWindowWidgetState();
  }
}

class _VipNicknameWindowWidgetState extends State<VipNicknameWindowWidget> {
  final LogService _logService = injection.get<LogService>();
  final AudioService _audioService = injection.get<AudioService>();
  final ClockService _clockService = injection.get<ClockService>();
  final AuthVipService _vipService = injection.get<AuthVipService>();
  final AuthFieldService _fieldService = injection.get<AuthFieldService>();
  final VipDateService _dateService = injection.get<VipDateService>();
  final VipNicknameChangeCubit _nicknameCubit = injection.get<VipNicknameChangeCubit>();
  final MessageService _messageService = injection.get<MessageService>();
  final TextEditingController _controller = TextEditingController();
  late AuthAccountModel _account = widget.account;
  bool _busy = false;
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
    });
  }

  void _submit() {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
    });
    _nicknameCubit.change(email: _account.email, nickname: _controller.text);
  }

  void _onChanged(BuildContext context, NotifierState<AuthAccountModel> state) {
    if (state.status.isPending) {
      return;
    }
    setState(() {
      _busy = false;
      if (state.status.isSuccess) {
        _account = state.value;
        _controller.clear();
        _error = '';
      }
    });
    if (!state.status.isSuccess) {
      _messageService.error(text: state.message);
      return;
    }
    _audioService.effect(effect: AudioEffect.success);
    _messageService.success(text: VipTextsConfig.nicknameChanged);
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
        child: ThemeWindowWidget(
          title: VipTextsConfig.nicknameTitle,
          closeLabel: VipTextsConfig.closeNickname,
          onClose: _close,
          tabs: const [],
          bodyHeight: ThemeSizesConfig.windowBodyHeight,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ThemeSizesConfig.spaceMd,
              children: [
                Text(
                  '${VipTextsConfig.nicknameCurrent} ${_account.nickname}',
                  style: ThemeTypographyConfig.subtitle,
                  textAlign: TextAlign.center,
                ),
                Text(info, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
                if (canChange) ...[
                  ThemeTextFieldWidget(
                    controller: _controller,
                    label: VipTextsConfig.nicknameField,
                    icon: ThemeIconsConfig.idCard,
                    obscure: false,
                    keyboardType: TextInputType.text,
                    valid: _controller.text.isNotEmpty && _error.isEmpty,
                    maxLength: AuthConfig.nicknameMaxLength,
                    errorText: _error,
                    onChanged: _changeText,
                    onSubmitted: (String value) {
                      _submit();
                    },
                  ),
                ],
              ],
            ),
          ),
          actions: [
            ThemeButtonWidget(
              label: VipTextsConfig.close,
              variant: ThemeButtonVariant.neutral,
              enabled: !_busy,
              busy: false,
              onPressed: _close,
            ),
            ThemeButtonWidget(
              label: VipTextsConfig.nicknameSubmit,
              variant: ThemeButtonVariant.primary,
              enabled: canChange && !_busy,
              busy: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
