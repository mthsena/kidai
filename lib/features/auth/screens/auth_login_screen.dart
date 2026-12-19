import 'package:material_ui/material_ui.dart';

import '../../../core/audio/models/audio_effect_model.dart';
import '../../../core/audio/models/audio_track_model.dart';
import '../../../core/audio/services/audio_service.dart';
import '../../../core/env/configs/env_config.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/message/configs/message_config.dart';
import '../../../core/message/services/message_service.dart';
import '../../../core/notifier/models/notifier_state.dart';
import '../../../core/notifier/widgets/notifier_listener.dart';
import '../../../core/preload/routes/ready_route.dart';
import '../../../core/preload/services/preload_version_service.dart';
import '../../../core/theme/configs/theme_background_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/routes/theme_window_route.dart';
import '../../../core/theme/widgets/theme_background_widget.dart';
import '../../../game/character/models/character_sex_model.dart';
import '../../skin_select/screens/skin_select_screen.dart';
import '../configs/auth_config.dart';
import '../configs/auth_texts_config.dart';
import '../cubits/auth_confirm_cubit.dart';
import '../cubits/auth_resend_code_cubit.dart';
import '../cubits/auth_sign_in_cubit.dart';
import '../cubits/auth_sign_up_cubit.dart';
import '../models/auth_account_model.dart';
import '../models/auth_document_model.dart';
import '../models/auth_mode_model.dart';
import '../models/auth_pending_model.dart';
import '../services/auth_field_service.dart';
import '../widgets/auth_confirm_form_widget.dart';
import '../widgets/auth_document_window_widget.dart';
import '../widgets/auth_form_widget.dart';
import '../widgets/auth_sign_in_form_widget.dart';
import '../widgets/auth_sign_up_form_widget.dart';

class AuthLoginScreen extends StatefulWidget {
  const AuthLoginScreen({
    super.key,
  });

  @override
  State<AuthLoginScreen> createState() {
    return _AuthLoginScreenState();
  }
}

class _AuthLoginScreenState extends State<AuthLoginScreen> {
  final LogService _logService = injection.get<LogService>();
  final AudioService _audioService = injection.get<AudioService>();
  final PreloadVersionService _versionService = injection.get<PreloadVersionService>();
  final AuthFieldService _fieldService = injection.get<AuthFieldService>();
  final MessageService _messageService = injection.get<MessageService>();
  final AuthSignInCubit _signInCubit = injection.get<AuthSignInCubit>();
  final AuthSignUpCubit _signUpCubit = injection.get<AuthSignUpCubit>();
  final AuthResendCodeCubit _resendCubit = injection.get<AuthResendCodeCubit>();
  final AuthConfirmCubit _confirmCubit = injection.get<AuthConfirmCubit>();
  final TextEditingController _nicknameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  AuthMode _mode = AuthMode.signIn;
  CharacterSex _sex = CharacterSex.boy;
  AuthPendingModel _pending = AuthPendingModel.empty();
  String _nicknameError = '';
  String _emailError = '';
  String _passwordError = '';
  String _codeError = '';
  int _errorMessage = MessageConfig.noMessage;
  bool _busy = false;
  final Set<AuthDocument> _accepted = {};

  @override
  void initState() {
    super.initState();
    _logService.send('auth_login_opened');
    _audioService.music(track: AudioTrack.login);
    if (EnvConfig.appEnv == EnvMode.stag) {
      _emailController.text = AuthConfig.testBoyEmail;
      _passwordController.text = AuthConfig.testBoyPassword;
    }
  }

  String get _version {
    return _versionService.version.value;
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _codeController.dispose();
    _signInCubit.close();
    _signUpCubit.close();
    _resendCubit.close();
    _confirmCubit.close();
    super.dispose();
  }

  void _changeMode(AuthMode mode) {
    setState(() {
      if (mode == AuthMode.signIn) {
        _accepted.clear();
      }
      _mode = mode;
      _nicknameError = '';
      _emailError = '';
      _passwordError = '';
      _codeError = '';
    });
  }

  Future<void> _readDocument(AuthDocument document) async {
    if (_busy) {
      return;
    }
    FocusScope.of(context).unfocus();
    final bool? agreed = await Navigator.of(context).push<bool>(
      ThemeWindowRoute<bool>(window: AuthDocumentWindowWidget(document: document)),
    );
    if (!mounted) {
      return;
    }
    if (agreed != true) {
      return;
    }
    setState(() {
      _accepted.add(document);
    });
  }

  void _check(AuthDocument document) {
    setState(() {
      _accepted.add(document);
    });
  }

  void _uncheck(AuthDocument document) {
    setState(() {
      _accepted.remove(document);
    });
  }

  void _changeSex(CharacterSex sex) {
    setState(() {
      _sex = sex;
    });
  }

  void _clearError(String value) {
    _messageService.dismiss(id: _errorMessage);
  }

  void _showError(String text) {
    _errorMessage = _messageService.error(text: text);
  }

  void _changeNickname(String value) {
    setState(() {
      _nicknameError = value.isEmpty ? '' : _fieldService.nicknameError(nickname: value);
    });
  }

  void _changeEmail(String value) {
    setState(() {
      _emailError = value.isEmpty ? '' : _fieldService.emailError(email: value);
    });
  }

  void _changePassword(String value) {
    setState(() {
      _passwordError = value.isEmpty ? '' : _fieldService.passwordError(password: value);
    });
  }

  void _changeCode(String value) {
    setState(() {
      _codeError = value.isEmpty ? '' : _fieldService.codeError(code: value);
    });
  }

  void _startBusy() {
    setState(() {
      _busy = true;
    });
  }

  void _signIn() {
    if (_busy) {
      return;
    }
    _startBusy();
    _signInCubit.signIn(email: _emailController.text, password: _passwordController.text);
  }

  void _signUp() {
    if (_busy || !_accepted.containsAll(AuthDocument.values)) {
      return;
    }
    _startBusy();
    _signUpCubit.signUp(
      accepted: Set.unmodifiable(_accepted),
      nickname: _nicknameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      sex: _sex,
    );
  }

  void _confirm() {
    if (_busy) {
      return;
    }
    _startBusy();
    _confirmCubit.confirm(email: _pending.email, code: _codeController.text);
  }

  void _resend() {
    if (_busy) {
      return;
    }
    _startBusy();
    _resendCubit.resend(email: _pending.email);
  }

  void _backToSignUp() {
    _codeController.clear();
    _changeMode(AuthMode.signUp);
  }

  void _onSignedIn(BuildContext context, NotifierState<AuthAccountModel> state) {
    if (state.status.isPending) {
      return;
    }
    if (state.status.isSuccess) {
      _audioService.effect(effect: AudioEffect.success);
      _openSkinSelect(account: state.value);
      return;
    }
    setState(() {
      _busy = false;
    });
    _showError(state.message);
  }

  void _onCodeSent(BuildContext context, NotifierState<AuthPendingModel> state) {
    if (state.status.isPending) {
      return;
    }
    final bool resent = _mode == AuthMode.confirm;
    setState(() {
      _busy = false;
    });
    if (!state.status.isSuccess) {
      _showError(state.message);
      return;
    }
    _codeController.clear();
    setState(() {
      _pending = state.value;
      _mode = AuthMode.confirm;
      _codeError = '';
    });
    if (resent) {
      _messageService.info(text: AuthTextsConfig.codeResent);
    }
  }

  Future<void> _openSkinSelect({
    required AuthAccountModel account,
  }) async {
    final NavigatorState navigator = Navigator.of(context);
    final ReadyRoute<void> route = ReadyRoute<void>(
      builder: (VoidCallback onReady) {
        return SkinSelectScreen(account: account, onReady: onReady);
      },
    );
    navigator.push(route);
    await route.shown;
    navigator.removeRouteBelow(route);
  }

  Widget _buildModeForm() {
    switch (_mode) {
      case AuthMode.signIn:
        return AuthSignInFormWidget(
          emailController: _emailController,
          passwordController: _passwordController,
          busy: _busy,
          onChanged: _clearError,
          onSubmit: _signIn,
        );
      case AuthMode.signUp:
        return AuthSignUpFormWidget(
          accepted: _accepted,
          onRead: _readDocument,
          onCheck: _check,
          onUncheck: _uncheck,
          nicknameController: _nicknameController,
          emailController: _emailController,
          passwordController: _passwordController,
          nicknameError: _nicknameError,
          emailError: _emailError,
          passwordError: _passwordError,
          sex: _sex,
          busy: _busy,
          onNicknameChanged: _changeNickname,
          onEmailChanged: _changeEmail,
          onPasswordChanged: _changePassword,
          onSexChanged: _changeSex,
          onSubmit: _signUp,
        );
      case AuthMode.confirm:
        return AuthConfirmFormWidget(
          email: _pending.email,
          demoCode: _pending.code,
          codeController: _codeController,
          codeError: _codeError,
          busy: _busy,
          onCodeChanged: _changeCode,
          onConfirm: _confirm,
          onResend: _resend,
          onBack: _backToSignUp,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return NotifierListener<AuthAccountModel>(
      notifier: _signInCubit,
      listener: _onSignedIn,
      child: NotifierListener<AuthAccountModel>(
        notifier: _confirmCubit,
        listener: _onSignedIn,
        child: NotifierListener<AuthPendingModel>(
          notifier: _signUpCubit,
          listener: _onCodeSent,
          child: NotifierListener<AuthPendingModel>(
            notifier: _resendCubit,
            listener: _onCodeSent,
            child: Scaffold(
              body: ThemeBackgroundWidget(
                asset: ThemeBackgroundConfig.login,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: ThemeSizesConfig.panelMaxWidth),
                        child: AuthFormWidget(
                          title: AuthTextsConfig.greeting,
                          mode: _mode,
                          version: _version,
                          onModeChanged: _changeMode,
                          child: _buildModeForm(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
