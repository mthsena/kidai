# Etapa 04 — Clareira jogável com avatar 3D, controles na tela e câmera livre

- **Estado:** APPROVED (2026-12-17)
- **Base:** commit `d88405c`, com o trabalho desta etapa ainda sem commit
- **Plataforma de teste:** macOS

## Como executar

```
fvm flutter run -d macos --dart-define-from-file=envs/stag.json
```

## O que foi entregue

- **Avatar:** a skin `boy_01` (GLB com animações) substitui o boneco provisório na clareira. Parado, toca `idle`; andando, `walk`; correndo, `run`, com transição de 0,2 s.
- **Direcional** no canto inferior esquerdo: move o avatar em qualquer direção, orientado pela câmera.
- **Câmera livre:**
  - Arrastar em área livre da tela gira e inclina.
  - Dois dedos abrindo aproximam e fechando afastam. No Mac, a rolagem ou a pinça do trackpad fazem o mesmo.
  - A câmera segue o avatar e mantém o ângulo escolhido.
- **Zoom moderado:** de 3,5 m a 9 m do avatar (antes ia de 3 a 16 m), com velocidade de zoom menor.
- **Toque no chão:** um toque rápido (até 12 px de deslocamento e 350 ms) em área livre leva o avatar ao ponto escolhido, com um anel creme no destino. Arrastar ou usar dois dedos não conta como toque.
- **Teclado:** setas ou WASD movem; Shift corre temporariamente.
- **Ações** no canto inferior direito: botão Andar/Correr, agora funcional. Pular e gestos entram na etapa 05.
- **Transparência:** o botão de olho no canto superior direito deixa o direcional e as ações com 35% de opacidade, sem desativá-los.
- **Limites:** o avatar não entra no lago e não sai da clareira. Se travar numa borda, para e volta ao repouso.
- **Código:**
  - `WorldAvatarMotionService` contém o movimento, em Dart puro e testado.
  - `CharacterAnimationService` reúne a lógica de animação, agora compartilhada entre o mundo e a prévia.
  - A câmera ganhou as funções de seguir o avatar e de achar o ponto do chão a partir do toque.
- **BUSINESS:** §3.1 recebeu o zoom moderado e a seção "Controles na tela". A etapa 04 está IN_PROGRESS.

## Verificações executadas

- `fvm flutter analyze`: sem problemas.
- `fvm flutter test`: 34 testes passando, com 9 novos:
  - movimento: chegada ao destino, mesma velocidade em reta e diagonal, corrida, cancelamento do destino pelo direcional, zona morta, giro, lago e borda;
  - direcional: arrastar e soltar.
- App rodado no macOS: a cena carregou com a skin (`world_scene_ready ... skin=boy_01 setup_ms=1473`). A conferência visual não foi possível porque o ambiente não tem permissão de captura de tela.

## Limitações conhecidas

- As velocidades (andar 1,3 m/s, correr 3,4 m/s) são estimativas, e os pés ainda podem deslizar. A sincronização da passada é da etapa 05.
- Ainda não há colisão com árvores, bancos e postes, e a câmera não desvia de obstáculos. Isso fica para a etapa 16.
- A escolha de skin no mundo é fixa em `boy_01` até a etapa 09.
- A transparência não é salva ao reabrir; a persistência fica para a etapa 10.

## Roteiro de validação manual

1. Abrir o app e conferir o menino parado, de costas para a câmera, em repouso.
2. Arrastar o direcional para várias direções, inclusive diagonais, e conferir caminhada e giro do corpo.
3. Girar a câmera arrastando a tela e mover de novo: "para cima" no direcional deve sempre levar para longe da câmera.
4. Aproximar e afastar (pinça ou rolagem) e conferir que os limites não ficam exagerados.
5. Tocar em pontos do chão depois de girar e aproximar, e conferir o anel e a chegada ao ponto tocado.
6. Tocar dentro do lago: o avatar deve parar na margem.
7. Usar WASD ou setas e Shift; alternar o botão Andar/Correr.
8. Ativar a transparência e conferir que direcional e ações continuam funcionando.
9. Avaliar a iluminação da skin dentro da clareira.

## Feedback

- 2026-12-17: aprovada pelo responsável.
- Pedidos registrados durante a etapa: zoom sem exagero; direcional no canto inferior esquerdo; arrastar para girar a câmera; pinça para aproximar e afastar; ações no canto inferior direito; opção de deixar os controles transparentes.
