# Etapa 12 — Revisão das animações das skins

Revisão parcial, aguardando a validação do responsável (AWAITING_VALIDATION). Cobre as 7 skins que existem hoje (boy_00 a boy_03, girl_00 e girl_02). Quando a etapa 08 terminar as meninas 03 a 05, repetir a medição e a inspeção com o catálogo completo antes de aprovar.

## O que mudou

- **Tela de revisão (só no ambiente stag):** abre no lugar do login quando o app roda com `--dart-define=REVIEW_ANIMATIONS=true`. Não usa conta nem grava skin.
  - À esquerda, a prévia 3D sobre o pedestal: arrastar gira a câmera em 360°, rolagem ou pinça aproximam.
  - À direita, um painel de vidro com:
    - a skin atual e as setas para a anterior e a próxima (passa pelas 7, meninos e meninas);
    - as 8 animações, em duas colunas;
    - pausar e continuar, repetir do início e as velocidades 1x, 0,5x e 0,25x.
- **Medição automática** (`scripts/art/review_animations.py`, Blender em segundo plano, só leitura dos GLBs): ossos, triângulos, duração, alcance do movimento, altura mínima e máxima dos pés e a costura do laço de cada clipe. Resultado em `.claude/artifacts/etapa_12/medidas.csv`; folha com uma pose de cada combinação em `.claude/artifacts/etapa_12/poses.png`.
- **Splash:** o splash do Flutter (`AppSplashWidget`) mostra a mesma `bg_splash.png` do splash nativo, sobre o mesmo preto, enquanto o app inicializa.
- **Carregamento só na abertura:** depois do splash, um único carregamento com barra monta os modelos, os retratos e o resto do que é pesado, e abre o login. Depois disso não há mais tela de carregamento: o Entrar do login gira enquanto a Escolha seu personagem monta escondida, e o Entrar da escolha gira enquanto o mapa monta; as telas aparecem prontas, com fade. Documentos, VIP, apelido, voltar ao login e sair do mapa abrem direto com fade.
- **Textos:** as abas do login são Entrar e Cadastrar, e o botão da escolha de personagem é só Entrar.
- **Escolha seu personagem:** o lápis de editar vem antes de "Olá, <apelido>!", e o botão de voltar ao login fica no canto inferior direito, abaixo do painel.
- **Celular e escala:** o app trava a paisagem já na abertura (manifesto do Android e Info.plist do iOS) e gira sozinho entre as duas paisagens. O layout é mobile first: tudo é desenhado numa base de 430 de altura e escalado pela tela (0,87 no iPhone 6s, até 1,4 em tablet e desktop), com margens menores no celular. A escolha de personagem ajusta as colunas à largura, mostra os cartões sem cortar e põe o voltar ao lado do painel. Auditoria sem overflow em todas as telas nos tamanhos dos celulares e do desktop.
- **Humor:** a primeira opção dos emotes (ou a tecla 1) abre a tabela de emojis do teclado, por categoria e sem os impróprios para a idade; segurar um emoji com tons mostra as variações, e o tom escolhido vira o padrão. O emoji escolhido aparece como buff ao lado do de corrida e no fim do apelido; o X da tabela limpa, e tocar fora fecha. Fica guardado na conta.
- **Termos e política:** a caixa marca direto, sem abrir a leitura; ela tem fundo claro e check verde, e os títulos não são sublinhados.
- **Design:** `.claude/DESIGN.md` reescrito com os pilares (fluido, limpo, vidro, alegre sem ser infantil, fácil, interativo, consistente e de todos), as camadas de vidro, o movimento e a interação. A seção 14 lista o que o código ainda não aplica.

- **Pés plantados no repouso:** a montagem travava o quadril em todas as animações, e no repouso dos meninos os pés deslizavam 15 cm. Agora só andar, correr e pular ficam no lugar (`scripts/art/build_skin.py`). No repouso e nos gestos, o quadril balança e os pés ficam parados (menos de 0,5 cm). Os 7 GLBs foram remontados.
- **Pulo:** os pés chegam a cerca de 80 cm em todas as skins. A altura soma o clipe e uma parábola de gravidade, e a fase no ar dura cerca de 0,6 s. Parado, agacha e sobe reto. Em movimento, sai direto do impulso com 40% a mais de velocidade (correndo vai mais longe), inclina o corpo para frente no ar e volta à passada ao tocar o chão. O pico e os momentos de saída e aterrissagem de cada skin foram medidos no GLB e ficam no enum da skin.
- **Controles sincronizados:** teclado e toque passam pela mesma ponte (`WorldInputService`). W, A, S, D e as setas movem o pino do direcional na tela. Shift liga e desliga a corrida, como segurar a bolinha de ação. Espaço e as teclas 1 a 4 deixam o botão correspondente pressionado enquanto estão apertadas.
- **Câmera:** com o personagem parado, ela fica onde você a deixou. Só volta para trás dele quando ele anda, recua ou gira.
- **HUD novo:**
  - no superior esquerdo, o card do personagem (face em círculo, apelido, Nv. 1 · Iniciante, barra de XP alta com "0 XP" dentro) e, abaixo, o buff de corrida, que aparece só com a corrida ligada;
  - no superior direito, empilhados: o minimapa com a seta do personagem, o menu e os emotes, que abrem para a esquerda;
  - embaixo, o direcional à esquerda (só a bolinha, ícone de direcional) e a bolinha de ação dupla à direita (seta para cima), do mesmo tamanho e na mesma altura;
  - todos os botões do HUD com 45 px (o menu reduzido em 25% serve de base);
  - ação dupla: tocar pula, segurar liga ou desliga a corrida (com vibração leve).
- **Ordem dos emotes:** 1 humor (emoji), 2 acenar, 3 dançar, 4 não, 5 sim, nos botões e nas teclas.
- **Cores:** mais vivas e saturadas, tiradas da natureza real: grama, céu, água, troncos, folhas, ipê-rosa, pedra e sol um pouco mais forte.
- **Interface:**
  - vidro mais transparente (60%);
  - botões que afundam ao tocar, clareiam sob o mouse e mostram o anel de foco do teclado;
  - painéis que entram com fade e subida curta;
  - o botão principal mostra um spinner enquanto envia.
- **Senha:** o olho no fim do campo mostra e esconde a senha.
- **Ícones:** Lucide 1.94.0 no traço padrão, mais fino, pela fonte oficial no projeto, sem pacote (`assets/fonts/Lucide.ttf` e `ThemeIconsConfig`). O Phosphor saiu do projeto.

## Resultado da medição (7 skins × 8 animações = 56 combinações)

- Todas as skins têm o esqueleto padrão de 65 ossos e as 8 animações; as 56 combinações carregam e posam sem erro.
- Malhas entre 10.146 e 11.166 triângulos.
- Laços (repouso, andar, correr, dançar) sem salto na costura; sim e não com diferença de 0,6 mm, imperceptível.
- **Para conferir no olho:** a boy_03 afunda os pés até 4,5 cm no chão no pulo e na dança e até 3 cm no andar e no correr; a boy_02 afunda até 2 cm. As outras ficam dentro de 1 cm.

## Como validar

1. Rode o app no stag com `--dart-define=REVIEW_ANIMATIONS=true`.
2. Em cada uma das 7 skins, toque nas 8 animações.
3. Gire a câmera em volta e aproxime nos ombros, mangas, cotovelos, mãos, cabelo, joelhos e pés.
4. Use 0,25x e a pausa para conferir dobras e interseções entre corpo e roupa.
5. No andar e no correr, confira se os pés não deslizam; na boy_03 e na boy_02, confira se os pés afundam no chão.
6. Troque de animação no meio de outra e confira se a transição é suave.
7. Rode o app sem a flag e confira o splash na abertura: a mesma imagem, sem salto, seguida do carregamento com barra e depois o login. Toque em Entrar e confira o spinner girando sem travar até a Escolha seu personagem aparecer pronta; na escolha, toque em Entrar e confira o mesmo até o mapa aparecer pronto. Abra documentos, VIP e apelido, saia do mapa e volte ao login: nenhuma tela de carregamento.
8. No login, use o olho para mostrar e esconder a senha e confira o spinner do botão Entrar. Em Cadastrar, marque e desmarque as caixas dos termos sem abrir a leitura. Na escolha de personagem, confira o lápis antes do Olá e o botão de voltar no canto inferior direito.
9. No mapa, confira:
   - o pulo parado, andando e correndo (altura, distância e inclinação);
   - os pés parados no repouso;
   - a câmera parada depois de girá-la com o personagem parado;
   - W, A, S, D e as setas movendo o pino do direcional;
   - tocar a bolinha de ação para pular e segurar para alternar a corrida;
   - Shift e o segurar mostrando e escondendo o buff de corrida;
   - Espaço e as teclas 1 a 4 afundando os botões;
   - o card e o buff à esquerda e o mapa, o menu e os emotes empilhados à direita, abrindo para a esquerda;
   - o minimapa seguindo o personagem;
   - o humor: abrir pelo botão e pela tecla 1, escolher, trocar o tom, ver o buff e o apelido, limpar com o X, sair e entrar de novo com o humor guardado;
   - as cores novas.
10. No iPhone 6s (ou simulador) e no J7, com o aparelho em pé, confira se o jogo abre deitado, se gira entre as duas paisagens e se login, escolha de personagem, HUD e humor cabem na tela com tamanhos confortáveis.
11. Diga quais combinações precisam de ajuste. Se nenhuma precisar, a etapa 12 fica parcial e aprovada até o catálogo completo.
