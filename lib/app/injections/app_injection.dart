import '../../core/injection/configs/injection_config.dart';
import '../../game/character/injections/character_injection.dart';
import '../../game/world/injections/world_injection.dart';

void loadAppInjections() {
  loadInjections();
  loadWorldInjections();
  loadCharacterInjections();
}
