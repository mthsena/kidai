import '../../core/injection/configs/injection_config.dart';
import '../../features/auth/injections/auth_injection.dart';
import '../../features/skin_select/injections/skin_select_injection.dart';
import '../../features/vip/injections/vip_injection.dart';
import '../../game/character/injections/character_injection.dart';
import '../../game/world/injections/world_injection.dart';

void loadAppInjections() {
  loadInjections();
  loadWorldInjections();
  loadCharacterInjections();
  loadAuthInjections();
  loadSkinSelectInjections();
  loadVipInjections();
}
