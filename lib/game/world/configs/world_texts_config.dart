abstract final class WorldTextsConfig {
  static const String backToSelection = 'Escolher personagem';
  static const String exitQuestion = 'Deseja mesmo sair?';
  static const String exitNo = 'Não';
  static const String exitYes = 'Sim';
  static const String cancelExit = 'Cancelar saída';
  static const String joystick = 'Direcional: arraste para mover o personagem';
  static const String makeControlsTransparent = 'Deixar controles transparentes';
  static const String makeControlsVisible = 'Deixar controles visíveis';
  static const String emotes = 'Emotes';
  static const String closeEmotes = 'Fechar emotes';
  static const String menu = 'Menu';
  static const String actionButton = 'Pular';
  static const String actionHintRunning = 'Toque para pular. Segure para andar devagar.';
  static const String actionHintWalking = 'Toque para pular. Segure para correr.';
  static const String runningBuff = 'Corrida ativa';
  static const String levelBeginner = 'Iniciante';
  static const String levelIntermediate = 'Intermediário';
  static const String levelAdvanced = 'Avançado';
  static const String levelPrefix = 'Nv.';
  static const String experience = 'XP';
  static const String minimap = 'Mapa da área';
  static const String closeMenu = 'Fechar menu';
  static const String sceneTitle = 'Carregando a clareira';
  static const String loadingWorld = 'Montando a clareira';
  static const String loadingAvatar = 'Preparando o avatar';
  static const String loadingAnimations = 'Preparando as animações';
  static const String loadingGraphics = 'Preparando os gráficos';
  static const String loadingFrames = 'Quase lá';
  static const String loadingDone = 'Pronto!';
  static const String showPerformance = 'Mostrar desempenho';
  static const String hidePerformance = 'Esconder desempenho';
  static const String performanceTitle = 'Desempenho';
  static const String fps = 'FPS';
  static const String frameAverage = 'Quadro médio';
  static const String frameP95 = 'Quadro 95%';
  static const String frameWorst = 'Pior quadro';
  static const String drawCalls = 'Chamadas de desenho';
  static const String triangles = 'Triângulos';
  static const String memory = 'Geometrias / texturas';
  static const String appMemory = 'Memória do app';
  static const String crowd = 'Personagens extras';
  static const String crowdButton = 'Personagens de teste';
  static const String sound = 'Som';
  static const String soundMusic = 'Música';
  static const String soundEffects = 'Efeitos';
  static const String closeSound = 'Fechar som';

  static String percent({
    required double value,
  }) {
    return '${(value * 100).round()}%';
  }

  static String exiting({required int seconds}) {
    return 'Saindo em ${seconds.toString().padLeft(2, '0')}...';
  }
}
