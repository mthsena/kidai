# Etapa 05 — Animações: repouso, andar, correr, pular, acenar, dançar, sim e não

- **Estado:** APPROVED (2026-12-17)
- **Base:** commit `565239e`, com o trabalho desta etapa ainda sem commit
- **Plataforma de teste:** macOS

## Como executar

```
fvm flutter run -d macos --dart-define-from-file=envs/stag.json
```

## O que foi entregue

- **Controles para celular e PC, ativos ao mesmo tempo:**

  | Ação | Celular (toque) | PC (teclado e mouse) |
  | --- | --- | --- |
  | Mover | Direcional: cima anda, baixo anda de costas, lados giram | W anda, S anda de costas, A e D giram (ou setas) |
  | Correr | Botão correr: um toque liga, outro desliga | Segurar Shift |
  | Pular | Botão pular, ao lado do de correr | Espaço |
  | Emotes | Botão de emotes: o menu abre para cima; escolher uma opção fecha o menu | Teclas 1 a 4: acenar, dançar, sim, não |
  | Girar a câmera | Arrastar na tela | Arrastar com o mouse (qualquer botão) |
  | Zoom | Pinça com dois dedos | Rodinha ou pinça do trackpad |
  | Ir até um ponto | Toque rápido no chão | Clique no chão |

- **Botões circulares da mesma família visual do direcional:**
  - Base creme translúcida com contorno, como a base do direcional.
  - Quando ativo, ficam azul-lagoa, como o botão do centro do direcional.
  - O botão de pular é o maior.
  - O balão de cada botão mostra a tecla equivalente.
- **Zoom:**
  - A câmera parte de 5,8 m do avatar; aproxima até 2,2 m e afasta até 8,2 m, na proporção 60/40.
  - É mais rápido e desliza suavemente até a distância pedida.
- **Movimento e câmera no estilo World of Warcraft:**
  - Para frente anda para onde o personagem olha; para trás anda de costas, mais devagar, com a caminhada tocada ao contrário.
  - Os lados giram o personagem, e a câmera gira junto, ficando atrás dele.
  - A câmera é só ponto de vista: girar, inclinar e dar zoom nunca muda o movimento.
  - Ao andar para frente sem mexer na câmera, ela volta suavemente para trás do personagem.
  - Girar correndo muda a direção na hora, sem derrapar; no ar, o embalo mantém a direção original.
- **Inércia:** o avatar acelera e desacelera de forma gradual e não para do nada.
- **Pulo:**
  - Parado, pula só para cima, com agachamento e recuperação completos.
  - Em movimento, mantém o embalo, ganha um impulso para frente e tem pouco controle no ar.
  - O clipe começa na decolagem e termina na aterrissagem, emendando na corrida ou na caminhada, sem deslizar no chão.
- **Emotes:**
  - Só começam com o avatar parado e mantêm a posição e a orientação atuais.
  - Dançar repete até o jogador mover o avatar.
  - Acenar, sim e não tocam uma vez e voltam ao repouso.
  - Qualquer comando de movimento interrompe o emote.
- **Pés sincronizados:**
  - O script mede a passada de cada skin (`--measure`): menino 1,33 m por ciclo andando e 2,13 m correndo; menina 1,29 m e 1,72 m.
  - O app ajusta o ritmo dos clipes à velocidade real a cada quadro, inclusive enquanto acelera e freia.
- **Dois carregamentos, com a mesma barra que enche de forma contínua, porcentagem e passo atual:**
  - **Inicial**, ao abrir o app: carrega o jogo como um todo (por enquanto, os arquivos de todas as skins, em cache) e só então abre o mundo, com um fade.
  - **De cena**, a cada entrada num mapa ou fase (hoje, a clareira): monta o cenário, prepara avatar e animações, pré-compila os shaders, espera os primeiros quadros e some suavemente.
- **Redução de movimento:** o repouso fica estático (sem respiração) e os emotes viram uma pose estática temporária.
- **BUSINESS atualizada (§3.1):**
  - controles de celular e PC;
  - zoom 60/40 e fluido;
  - pulo com embalo e inércia;
  - emotes sem virar para a câmera;
  - medição da passada no pipeline.

## Verificações executadas

- `fvm flutter analyze`: sem problemas.
- `fvm flutter test`: 49 testes passando.
  - Movimento: aceleração, inércia, embalo e impulso do pulo.
  - Máquina de ações: pulo parado e em movimento, aterrissagem, emotes e interrupções.
  - HUD: menu de emotes abrindo para cima, correr, pular.
- App rodado no macOS: a cena carregou sem erros.
- Blender: medidas de passada, curva do pulo e conferência de que os emotes não deslocam o quadril.

## Limitações conhecidas

- **Corrida da menina:** a passada dela é mais curta, então o clipe roda cerca de 1,4 vez mais rápido para acompanhar a velocidade comum a todas as skins.
- **Altura do pulo:** vem da animação do Mixamo; não há física vertical própria.
- **Colisões:** ainda não há colisão com árvores e bancos (etapa 16).

## Roteiro de validação manual

1. Andar e correr com o direcional e com WASD + Shift, e conferir se os pés não deslizam.
2. Soltar o comando correndo e conferir a parada gradual.
3. Pular parado (só para cima) e pular correndo (embalo à frente, sem deslizar ao tocar o chão).
4. Abrir o menu de emotes, escolher cada um e conferir que o menu fecha e o avatar não gira.
5. Usar as teclas 1 a 4; mover durante um emote e conferir a interrupção.
6. Testar o zoom: alcance, proporção, velocidade e suavidade.
7. Andar para frente, de costas e girar com A/D ou o direcional; girar a câmera andando e conferir que o movimento não muda.
8. Ativar a transparência e conferir os botões circulares.

## Feedback

- 2026-12-17: aprovada pelo responsável, com a tela de carregamento incluída. Em seguida, o carregamento foi dividido em inicial (jogo todo) e de cena (cada mapa ou fase), a pedido do responsável.

- Durante a etapa: zoom 60/40, mais rápido e fluido; controles de celular e PC; correr por toque liga/desliga; menu de emotes para cima; botões circulares como o direcional; pulo com embalo; aterrissagem sem deslizar; emotes sem virar para a câmera; movimento e câmera no estilo World of Warcraft (câmera só como vista; direcional move e gira o personagem). Câmera aprovada pelo responsável.
