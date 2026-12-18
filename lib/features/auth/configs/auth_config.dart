abstract final class AuthConfig {
  static const double documentMaxWidth = 720;
  static const int passwordMinLength = 6;
  static const int passwordMaxLength = 64;
  static const int nicknameMinLength = 3;
  static const int nicknameMaxLength = 16;
  static const int emailMaxLength = 254;
  static const int codeLength = 6;
  static const int saltBytes = 16;
  static const int vipPeriodMonths = 1;
  static const int nicknameChangeMonths = 3;
  static const String storageAccountsKey = 'skooland_accounts';
  static const String emailPattern = r'^[^@\s]+@[^@\s]+\.[^@\s]+$';
  static const String codePattern = r'^[0-9]{6}$';
  static const String nicknamePattern = r'^[A-Za-z_]+$';
  static const String nicknameSeparator = '_';
  static const String testBoyEmail = 'menino@menino.com';
  static const String testBoyPassword = 'menino';
  static const String testBoyNickname = 'Menino';
  static const String testGirlEmail = 'menina@menina.com';
  static const String testGirlPassword = 'menina';
  static const String testGirlNickname = 'Menina';
  static const List<String> blockedTerms = [
    'merda',
    'porra',
    'caralho',
    'puta',
    'bosta',
    'buceta',
    'foder',
    'fodase',
    'viado',
    'arrombado',
    'cuzao',
    'babaca',
    'otario',
    'imbecil',
    'retardado',
    'piroca',
    'xoxota',
    'porno',
    'sexo',
    'nazi',
    'hitler',
    'fuck',
    'shit',
    'bitch',
  ];
}
