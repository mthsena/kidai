import '../../../game/character/models/character_skin_model.dart';
import '../configs/auth_config.dart';
import '../models/auth_account_model.dart';

class AuthVipService {
  bool isActive({
    required AuthAccountModel account,
    required DateTime now,
  }) {
    return now.isBefore(account.vipUntil);
  }

  int daysLeft({
    required AuthAccountModel account,
    required DateTime now,
  }) {
    if (!isActive(account: account, now: now)) {
      return 0;
    }
    return (account.vipUntil.difference(now).inMinutes / Duration.minutesPerDay).ceil();
  }

  AuthAccountModel activate({
    required AuthAccountModel account,
    required DateTime now,
  }) {
    if (isActive(account: account, now: now)) {
      return account.withVip(vipUntil: account.vipUntil, vipRenews: true);
    }
    return account.withVip(
      vipUntil: addMonths(date: now, months: AuthConfig.vipPeriodMonths),
      vipRenews: true,
    );
  }

  AuthAccountModel cancel({
    required AuthAccountModel account,
  }) {
    return account.withVip(vipUntil: account.vipUntil, vipRenews: false);
  }

  AuthAccountModel refresh({
    required AuthAccountModel account,
    required DateTime now,
  }) {
    DateTime until = account.vipUntil;
    while (account.vipRenews && !now.isBefore(until)) {
      until = addMonths(date: until, months: AuthConfig.vipPeriodMonths);
    }
    final AuthAccountModel renewed = account.withVip(vipUntil: until, vipRenews: account.vipRenews);
    if (renewed.skin.vip && !isActive(account: renewed, now: now)) {
      return renewed.withSkin(skin: CharacterSkin.firstFree(sex: renewed.sex));
    }
    return renewed;
  }

  bool canUse({
    required AuthAccountModel account,
    required CharacterSkin skin,
    required DateTime now,
  }) {
    return skin.sex == account.sex && (!skin.vip || isActive(account: account, now: now));
  }

  DateTime nextNicknameChange({
    required AuthAccountModel account,
  }) {
    if (!account.nicknameChangedAt.isAfter(AuthAccountModel.never())) {
      return AuthAccountModel.never();
    }
    return addMonths(date: account.nicknameChangedAt, months: AuthConfig.nicknameChangeMonths);
  }

  bool canChangeNickname({
    required AuthAccountModel account,
    required DateTime now,
  }) {
    return isActive(account: account, now: now) && !now.isBefore(nextNicknameChange(account: account));
  }

  DateTime addMonths({
    required DateTime date,
    required int months,
  }) {
    final DateTime firstOfTarget = DateTime(date.year, date.month + months);
    final int lastDay = DateTime(firstOfTarget.year, firstOfTarget.month + 1, 0).day;
    final int day = date.day > lastDay ? lastDay : date.day;
    return DateTime(
      firstOfTarget.year,
      firstOfTarget.month,
      day,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
    );
  }
}
