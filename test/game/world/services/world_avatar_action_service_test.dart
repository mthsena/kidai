import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/character/models/character_animation_model.dart';
import 'package:skooland/game/character/models/character_jump_model.dart';
import 'package:skooland/game/world/configs/world_avatar_config.dart';
import 'package:skooland/game/world/services/world_avatar_action_service.dart';

void main() {
  const CharacterJumpModel jump = CharacterJumpModel(peakMeters: 0.5, takeoffRatio: 0.4, landingRatio: 0.6);
  late WorldAvatarActionService service;

  setUp(() {
    service = WorldAvatarActionService();
    service.configure(
      durations: {
        CharacterAnimation.jump: 2,
        CharacterAnimation.wave: 3,
        CharacterAnimation.dance: 20,
        CharacterAnimation.yes: 2.5,
        CharacterAnimation.no: 1.8,
      },
      jump: jump,
    );
  });

  double clip(double from, double to) {
    return (to - from) * 2 / WorldAvatarConfig.jumpTimeScale;
  }

  void tick({
    required double seconds,
    bool moving = false,
    bool steering = false,
    bool running = false,
  }) {
    service.update(delta: seconds, moving: moving, steering: steering, running: running);
  }

  test('alterna repouso, andar e correr conforme o movimento', () {
    expect(service.animation, CharacterAnimation.idle);
    tick(seconds: 0.1, moving: true);
    expect(service.animation, CharacterAnimation.walk);
    tick(seconds: 0.1, moving: true, running: true);
    expect(service.animation, CharacterAnimation.run);
    tick(seconds: 0.1);
    expect(service.animation, CharacterAnimation.idle);
  });

  test('pulo parado agacha, voa, aterrissa e volta ao repouso', () {
    expect(service.request(action: CharacterAnimation.jump, moving: false), isTrue);
    expect(service.startRatio, 0);
    expect(service.isJumping, isTrue);
    expect(service.isAirborne, isFalse);
    expect(service.consumeTakeoff(), isFalse);
    tick(seconds: clip(0, jump.takeoffRatio) + 0.01);
    expect(service.isAirborne, isTrue);
    expect(service.consumeTakeoff(), isTrue);
    expect(service.consumeTakeoff(), isFalse);
    tick(seconds: WorldAvatarConfig.jumpAirSeconds);
    expect(service.isAirborne, isFalse);
    expect(service.animation, CharacterAnimation.jump);
    tick(seconds: clip(jump.landingRatio, WorldAvatarConfig.jumpExitRatio));
    expect(service.animation, CharacterAnimation.idle);
  });

  test('pulo em movimento decola na hora e volta a correr na aterrissagem', () {
    service.request(action: CharacterAnimation.jump, moving: true);
    expect(service.startRatio, jump.takeoffRatio);
    expect(service.isAirborne, isTrue);
    expect(service.consumeTakeoff(), isTrue);
    tick(seconds: WorldAvatarConfig.jumpAirSeconds - 0.02, moving: true, steering: true, running: true);
    expect(service.animation, CharacterAnimation.jump);
    tick(seconds: 0.03, moving: true, steering: true, running: true);
    expect(service.animation, CharacterAnimation.run);
  });

  test('os pés chegam à altura alvo no meio do voo e voltam ao chão', () {
    service.request(action: CharacterAnimation.jump, moving: true);
    expect(service.jumpHeight, 0);
    tick(seconds: WorldAvatarConfig.jumpAirSeconds / 2, moving: true);
    expect(service.jumpHeight + jump.peakMeters, closeTo(WorldAvatarConfig.jumpPeakMeters, 0.001));
    tick(seconds: WorldAvatarConfig.jumpAirSeconds / 2 + 0.01, moving: true);
    expect(service.jumpHeight, 0);
  });

  test('no ar o clipe é esticado para durar o voo inteiro', () {
    service.request(action: CharacterAnimation.jump, moving: true);
    final double airClip = (jump.landingRatio - jump.takeoffRatio) * 2;
    expect(service.jumpTimeScale * WorldAvatarConfig.jumpAirSeconds, closeTo(airClip, 0.0001));
  });

  test('pulo parado faz a recuperação completa, mas termina na aterrissagem se começar a andar', () {
    service.request(action: CharacterAnimation.jump, moving: false);
    tick(seconds: clip(0, jump.takeoffRatio) + WorldAvatarConfig.jumpAirSeconds + 0.05);
    expect(service.animation, CharacterAnimation.jump);
    tick(seconds: 0.01, moving: true, steering: true);
    expect(service.animation, CharacterAnimation.walk);
  });

  test('gesto só começa parado', () {
    expect(service.request(action: CharacterAnimation.wave, moving: true), isFalse);
    expect(service.request(action: CharacterAnimation.wave, moving: false), isTrue);
    expect(service.animation, CharacterAnimation.wave);
  });

  test('andar interrompe o gesto, mas o embalo residual não', () {
    service.request(action: CharacterAnimation.dance, moving: false);
    tick(seconds: 0.1, moving: true);
    expect(service.animation, CharacterAnimation.dance);
    tick(seconds: 0.1, moving: true, steering: true);
    expect(service.animation, CharacterAnimation.walk);
  });

  test('dançar repete até o avatar andar', () {
    service.request(action: CharacterAnimation.dance, moving: false);
    tick(seconds: 60);
    expect(service.animation, CharacterAnimation.dance);
  });

  test('gesto sem repetição termina e volta ao repouso', () {
    service.request(action: CharacterAnimation.no, moving: false);
    tick(seconds: 1.9);
    expect(service.animation, CharacterAnimation.idle);
  });

  test('o gesto não interrompe o pulo, mas o pulo interrompe o gesto', () {
    service.request(action: CharacterAnimation.jump, moving: false);
    expect(service.request(action: CharacterAnimation.wave, moving: false), isFalse);
    tick(seconds: 3);
    service.request(action: CharacterAnimation.wave, moving: false);
    expect(service.request(action: CharacterAnimation.jump, moving: false), isTrue);
  });

  test('cada pedido aceito gera uma nova versão para tocar a animação', () {
    final int before = service.version;
    service.request(action: CharacterAnimation.yes, moving: false);
    service.request(action: CharacterAnimation.yes, moving: false);
    expect(service.version, before + 2);
  });
}
