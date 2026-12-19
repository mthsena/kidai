abstract final class AuthTextsConfig {
  static const String greeting = 'Olá, Visitante!';
  static const String signInTab = 'Entrar';
  static const String signUpTab = 'Cadastrar';
  static const String terms = 'Termos de Uso';
  static const String privacy = 'Política de Privacidade';
  static const String documentsRequired =
      'Você deve concordar com os Termos de uso e Políticas de privacidade para continuar.';
  static const String documentsPrefix = 'Você deve concordar com os ';
  static const String termsLink = 'Termos de uso';
  static const String documentsJoin = ' e ';
  static const String privacyLink = 'Políticas de privacidade';
  static const String documentsSuffix = ' para continuar.';
  static const String documentsAgreement = 'Concordo com os Termos de uso e as Políticas de privacidade';
  static const String agree = 'Li e concordo';
  static const String documentUnavailable = 'Não foi possível abrir o documento.';
  static const String retry = 'Tentar novamente';
  static const String nickname = 'Apelido';
  static const String email = 'E-mail';
  static const String password = 'Senha';
  static const String code = 'Código';
  static const String signIn = 'Entrar';
  static const String signUp = 'Cadastrar';
  static const String confirm = 'Confirmar';
  static const String resend = 'Reenviar código';
  static const String closeDocument = 'Fechar documento';
  static const String back = 'Voltar';
  static const String confirmTitle = 'Confirme seu e-mail';
  static const String confirmSent = 'Enviamos um código de 6 dígitos para';
  static const String demoCode = 'Demonstração: nenhum e-mail é enviado. Use o código';
  static const String codeResent = 'Enviamos um novo código.';
  static const String invalidCredentials = 'E-mail ou senha incorretos.';
  static const String emailFormat = 'Digite um e-mail válido, como nome@exemplo.com.';
  static const String emailTaken = 'Esse e-mail já tem conta.';
  static const String passwordLength = 'A senha precisa ter de 6 a 64 caracteres.';
  static const String nicknameLength = 'O apelido precisa ter de 3 a 16 caracteres.';
  static const String nicknameCharacters = 'Use só letras sem acento e _ no apelido.';
  static const String nicknameBlocked = 'Esse apelido não é permitido. Escolha outro.';
  static const String nicknameTaken = 'Esse apelido já está em uso.';
  static const String codeFormat = 'O código tem 6 números.';
  static const String codeWrong = 'Código incorreto. Confira o e-mail e tente de novo.';
  static const String signUpMissing = 'Cadastro não encontrado. Crie a conta de novo.';
  static const String accountMissing = 'Conta não encontrada.';
  static const String skinVipRequired = 'Essa skin é VIP. Ative o VIP para usar.';
  static const String vipRequired = 'Essa opção é só para contas VIP.';
  static const String nicknameCooldown = 'O apelido só pode ser trocado uma vez a cada 3 meses.';
  static const String nicknameSame = 'Esse já é o seu apelido.';
  static const String skinNotAllowed = 'Essa skin não está disponível para esta conta.';

  static String version({
    required String version,
  }) {
    return 'Versão: $version';
  }
}
