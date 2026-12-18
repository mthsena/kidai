abstract final class WorldTextsConfig {
  static const String backToSelection = 'Escolher personagem';
  static const String exitQuestion = 'Deseja mesmo sair?';
  static const String exitNo = 'Não';
  static const String exitYes = 'Sim';
  static const String cancelExit = 'Cancelar saída';
  static const String joystick = 'Direcional: arraste para mover o personagem';
  static const String makeControlsTransparent = 'Deixar controles transparentes';
  static const String makeControlsVisible = 'Deixar controles visíveis';
  static const String runOn = 'Correr (ou segure Shift)';
  static const String runOff = 'Parar de correr';
  static const String jump = 'Pular (Espaço)';
  static const String emotes = 'Emotes';
  static const String closeEmotes = 'Fechar emotes';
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

  static String exiting({required int seconds}) {
    return 'Saindo em ${seconds.toString().padLeft(2, '0')}...';
  }
}
