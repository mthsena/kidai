# SkooLand • Design (UI e UX)

Fonte da verdade da interface do SkooLand: direção visual, cores, vidro, tipografia, geometria, movimento, interação, componentes, telas, fluxos e o roteiro para implementar. A business vem antes deste documento; a development e as skills vêm depois. Os valores vivem no código, em `lib/core/theme/` (paleta, cores, tamanhos, tipografia, movimento e componentes), e este documento explica como usá-los. Para mudar uma cor, um tamanho, uma duração ou um estilo, mude o config do tema e atualize este documento. O que ainda não existe no código está listado na seção 14.

## 01 • Direção

SkooLand é uma cidade jogável para meninos e meninas de 9 a 15 anos. A interface tem cara de jogo, não de aplicativo nem de livro escolar: é **fluida, limpa, de vidro, alegre e fácil**, madura o bastante para um pré-adolescente sentir que o jogo é dele.

**A frase que guia tudo:** o mundo é colorido, a interface é vidro claro por cima dele, e o amarelo mostra o próximo passo.

### Pilares

| Pilar | O que significa na prática |
| --- | --- |
| **Fluido** | Nada aparece ou some de repente. Painéis entram deslizando com opacidade, telas trocam por fade, a barra de carregamento nunca salta. Toda resposta ao toque começa no mesmo quadro. |
| **Limpo** | Poucos elementos por tela, muito respiro, uma ação principal. Sem moldura dentro de moldura, sem textura de fundo nos painéis, sem enfeites que não informam nada. |
| **Vidro** | O conteúdo fica em painéis de vidro branco translúcido sobre a arte do mundo. O jogador nunca perde de vista onde está. |
| **Alegre, não infantil** | A alegria vem das cores do mundo, dos personagens, do movimento e da recompensa pelo que o jogador faz. Não vem de letras infladas, arco-íris, mascote na interface, confete permanente ou diminutivos. |
| **Fácil** | Cada tela responde em um olhar: onde estou, o que posso fazer agora, o que aconteceu quando toquei. Ícones conhecidos, textos curtos, alvos grandes. |
| **Interativo** | Tudo que se toca reage: afunda ao pressionar, clareia sob o mouse, mostra o foco do teclado. Escolhas aparecem na hora (a prévia 3D muda junto com o cartão). |
| **Consistente** | Os mesmos componentes, cores, cantos e tempos em todas as telas. Uma peça nova nasce no tema, não na tela. |
| **De todos** | Meninos e meninas veem a mesma paleta, os mesmos controles e o mesmo tom de voz. Nada de azul para eles e rosa para elas. Os personagens expressam estilos diferentes; a interface é a mesma para todos. |

### Cara de jogo

- **Peças com volume:** botões, ícones e selos têm acabamento acetinado: degradê do tom claro (em cima) para o tom-base, reflexo suave na metade de cima, base mais escura do mesmo tom que dá profundidade, sombra suave e nenhum contorno escuro. Ao tocar, a peça afunda.
- **Vidro sobre o mundo:** a arte do cenário vai até a borda da tela; o vidro separa a tarefa do cenário.
- **O mundo é a decoração:** use o sol, as flores e o avião de papel da própria arte como pontos de interesse. Deixe o céu e a água livres de ornamentos adicionais.
- **Recompensa no momento certo:** brilho, ✓ e animação curta aparecem quando o jogador conquista algo, e somem. Nada pisca sem motivo.

### O que evitar

- Fontes de quadrinho, letras com contorno grosso ou tamanhos inflados.
- Cores de primeira infância (pastéis aguados, arco-íris em tudo) e cores por gênero.
- Mascote ou personagem desenhado dentro dos painéis.
- Vidro sobre vidro, painel dentro de painel, sombras pesadas e contornos pretos.
- Movimento elástico, quique, tremida, desfoque animado e brilho contínuo fora do carregamento.
- Telas que mudam de tamanho ou posição enquanto o jogador lê.

## 02 • Cor

Tons-base em `ThemePaletteConfig`, papéis em `ThemeColorsConfig`. A paleta é a mesma da cena 3D: o mundo deriva desses tons. As cores são vivas e saturadas, tiradas da natureza real e pensadas para a faixa de 12 anos: verde de grama de verdade, céu de dia limpo, água azul profunda, troncos marrom-escuros, ipê-rosa e ipê-amarelo, pedra cinza quente. Nada de pastel aguado. Os tons do cenário ficam em `WorldPaletteConfig`.

| Papel | Token | Valor | Uso |
| --- | --- | --- | --- |
| Texto | `ink` | #1B2A4E | títulos, rótulos, ícones sobre claro e contornos da cena |
| Texto de apoio | `inkSoft` | #4B587A | legendas e dicas |
| Ação principal | `primary` (sunshine) | #FFC21A | uma ação dominante por tela, com texto `ink` |
| Brilho da ação | `primaryGlow` (sunshineGlow) | #FFF1C2 | reflexo que percorre a barra de carregamento |
| Seleção e ativo | `secondary` (lagoon) | #00847A | aba ou opção escolhida, botão ligado, foco e borda de seleção, com texto branco |
| Neutro | `white` | #FFFFFF | botões secundários e superfícies |
| Superfície creme | `surface` (cream) | #FFFBF2 | campos e fundos sólidos |
| Borda de campo | `rim` (beige) | #EADFC8 | campo em repouso |
| Sucesso | `grass` | #58B83C | campo válido e selo de seleção |
| Erro | `coral` | #F2564A | campo com erro e ação destrutiva |
| Destaque extra | `lilac` | #8C5CF0 | identidade, conquistas e raridade |
| Céu | `sky` e `skyDeep` | #8FD4FA e #48B2EE | fundos de tela e da cena |
| Desativado | `disabled` e `onDisabled` | #E4DED6 e #6E6470 | qualquer controle desativado |
| Splash | `splash` (black) | #000000 | fundo do splash nativo e do `AppSplashWidget` |

**Equilíbrio.** O cenário traz a maior parte da cor. A interface é majoritariamente branca (vidro, botões neutros) e tinta (`ink`). O verde-azulado marca o que está escolhido ou ligado. O amarelo aparece uma vez por tela, na ação principal, e nos selos de VIP e cadeado. Coral, verde e lilás são pontuais: estado, sucesso e conquista.

**Contraste.** No mínimo 4,5:1 para texto comum e 3:1 para texto grande e contornos funcionais. O teste `theme_contrast_service_test` cobre os pares do tema. Nunca comunicar estado só pela cor: use também ícone ou texto, como ✓, ! ou o nome do nível.

**Nome sobre a cena.** O apelido acima do personagem é branco com sombra preta (`nameplate`), legível sobre qualquer fundo.

## 03 • Vidro e camadas

A tela tem no máximo quatro camadas, sempre nesta ordem:

| Camada | O que é | Regra |
| --- | --- | --- |
| 1. Mundo | arte de `assets/backgrounds/` ou a cena 3D | vai até a borda, nítida, sem escurecer |
| 2. Vidro | `ThemePanelWidget`, joystick, avisos do HUD | agrupa a tarefa; um painel por assunto |
| 3. Peças | botões, campos, cartões, selos | ficam sobre o vidro ou soltas sobre o mundo (botões de ação) |
| 4. Diálogo | confirmação ("Deseja mesmo sair?") | vidro centralizado sobre um véu `ink` translúcido; é a única camada que escurece o mundo |

**Vidro.** O painel faz o recorte com raio 26, aplica desfoque sigma 18 e preenche de branco com alfa 0,6 (`glass`), deixando o mundo aparecer um pouco mais. A borda é branca com alfa 0,9 e 1,5 de espessura (`glassBorder`, `panelRim`), e a sombra é `ink` com alfa 0,18, deslocamento (0, 6) e blur 18. Padding interno 24. Agrupe as ações num painel só e evite vidros sobrepostos. Se o desfoque pesar no aparelho, a alternativa é vidro sem desfoque, com o mesmo branco translúcido.

**Quando usar vidro.** Formulários, escolhas, ofertas, avisos e controles do HUD. Botões de ação soltos (voltar, editar, sistema do HUD) são peças com volume e ficam direto sobre o mundo.

## 04 • Tipografia

Nunito, fonte variável embutida, com pesos pelo eixo `wght`. Arredondada e amigável sem ser infantil. Estilos em `ThemeTypographyConfig`.

| Estilo | Tamanho | Peso | Uso |
| --- | --- | --- | --- |
| `title` | 24 | 900 | título da tela ou do painel |
| `display` | 22 (30 no logo) | 900 | logo e números de destaque (preço, contagem) |
| `subtitle` | 17 | 800 | seção, grupo e frases do carregamento |
| `label` | 15 | 900 | botões e rótulos |
| `body` | 15 | 600 | instruções e mensagens |
| `caption` | 12,5 | 700 | dicas, legendas, nomes nos cartões e versão do jogo |
| `nameplate` | 15 | 900 | apelido sobre a cena, branco com sombra preta |

Hierarquia curta: no máximo três estilos por painel (título, corpo e rótulo, por exemplo). Frases curtas, em caixa de frase, com no máximo uns 60 caracteres por linha. Nada em caixa alta além de siglas. Respeite a ampliação de fonte do sistema.

## 05 • Geometria e tela

- **Mobile first, proporcional:** o layout é desenhado para caber no iPhone 6s deitado (667 × 375) e em Androids de entrada (640 × 360). Todo o app é desenhado numa tela base de 430 de altura e escalado pela altura real da tela (`ThemeScaleWidget`, fator = menor lado ÷ 430, entre 0,8 e 1,4). Assim, cada medida do tema vale como uma porcentagem da altura: 48 é 11% da altura, 24 é 5,6%. No iPhone 6s a escala é 0,87, e botões e painéis ficam menores para caber. Em celulares maiores o design só cresce um pouco, na proporção da tela; acima de 1,4 (tablets e desktop) ele para de crescer e o espaço extra vai para o layout, que é adaptativo: larguras em fração da tela (painéis, grade de skins), grades que ganham colunas e conteúdo que rola dentro do painel. O 3D renderiza na resolução física real, sem perder nitidez com a escala. A maioria dos componentes cabe visível na tela sem rolar, com proporções boas para jogar; só listas longas e formulários grandes rolam.
- **Espaçamento** (`ThemeSizesConfig`): 4, 8, 12, 16, 24 e 32. Entre grupos, 24; dentro de um grupo, 8 a 12.
- **Cantos:** 10 em blocos pequenos, 16 em campos e cartões, 22 em blocos grandes e 26 em painéis. A pílula serve para botões. Tudo é arredondado; nada tem canto vivo.
- **Toque:** área mínima de 48 × 48 para qualquer ação. Botões têm 48 de altura e ícones têm 22. Entre dois alvos, ao menos 8 de distância.
- **Tela:** só paisagem, otimizada para 16:9. No macOS a janela abre em 1280 × 720, com mínimo de 960 × 540.
- **Conferência:** confira cada tela em 640 × 360 (Android de entrada), 667 × 375 (iPhone 6s), 844 × 390 e 1280 × 720, sem overflow. Se o conteúdo não couber, use rolagem dentro do painel.
- **Área segura:** o cenário vai até a borda da tela. Conteúdo interativo fica dentro da SafeArea com margem de 16 no celular e 24 em telas altas (`ThemeLayoutConfig`, compacto abaixo de 480 de altura na base escalada).
- **Largura dos painéis:** formulários e ofertas até 480 (`panelMaxWidth`); a grade de skins ocupa metade da tela.

## 06 • Movimento e fluidez

Movimento explica o que mudou; não é enfeite. Use opacidade e deslocamentos curtos, sempre com desaceleração no fim.

| Token | Duração | Curva | Uso |
| --- | --- | --- | --- |
| `motionPress` | 90 ms | `easeOut` | a peça afunda ao pressionar e volta ao soltar |
| `motionShort` | 160 ms | `easeOutCubic` | troca de seleção, hover, foco, estado de campo, troca de aba |
| `motionMedium` | 240 ms | `easeOutCubic` na entrada, `easeInCubic` na saída | painel ou aviso entrando e saindo, diálogo, troca de conteúdo dentro do painel |
| `motionLong` | 450 ms | `easeOut` | saída do carregamento e troca de tela por fade |
| Frase do carregamento | 600 ms a cada 3,5 s | `easeOut` | fade entre frases |
| Brilho do carregamento | 1,4 s por ciclo | linear | reflexo atravessando a barra |

**Regras:**
- **Entrada de painel:** opacidade de 0 a 1 e subida de 16 px, em `motionMedium`. Saída: o inverso, mais curta.
- **Troca de tela:** sempre pelo preload compartilhado ou por fade (`motionLong`). Nunca um corte seco nem slide lateral.
- **Pressionar:** a peça com volume perde a profundidade (base 4 → 1) e o conteúdo desce o mesmo tanto, em `motionPress`. Ao soltar, volta.
- **Sem saltos:** o tamanho e a posição dos controles não mudam com o estado. Texto que alterna (frases, contagem) tem espaço reservado para o maior valor.
- **Proibido:** quique, elástico, tremida, rotação decorativa, desfoque animado e brilho contínuo fora do carregamento.
- **Movimento reduzido:** com a opção do sistema ligada, as transições ficam imediatas, o brilho para e nada desliza; só a opacidade muda, sem duração.

## 07 • Interação e feedback

| Situação | Comportamento |
| --- | --- |
| Toque ou clique | Resposta visual no mesmo quadro (a peça afunda), sem esperar a rede e sem mudar a largura do controle. |
| Mouse por cima (desktop) | A peça clareia levemente e o cursor vira mão, em `motionShort`. |
| Foco por teclado | Anel verde-azulado de 3 por fora da peça. Tab segue a ordem de leitura; Enter e Espaço ativam. |
| Selecionado | Borda verde-azulada e selo ✓ verde; a prévia muda junto. |
| Enviando | Desative o reenvio e mantenha o espaço do controle. Para esperas longas, diga o que está acontecendo. |
| Erro recuperável | Mensagem perto da causa, em frase curta e concreta, preservando o que o jogador digitou. |
| Desativado | Cinza (`disabled`) e sem resposta. Explique a condição junto ao controle. |
| Bloqueado (VIP) | Cadeado amarelo no canto; tocar explica o motivo e oferece o caminho, sem punir. |
| Carregamento | Barra dourada sempre cheia com um reflexo claro percorrendo em 1,4 s. A largura permanece fixa. A conclusão real inicia a saída sem espera artificial. |
| Sucesso | Siga para o próximo passo. Um ✓ ou brilho curto confirma; nada de confete permanente. |

**Sons e vibração:** quando a identidade sonora (business, seção 6.1) entrar, cada toque em peça com volume tem um som curto e suave, e o sucesso tem um som próprio. Sempre com alternativa visual.

## 08 • Componentes

Ficam em `lib/core/theme/widgets/`. As telas não desenham botões, campos ou painéis próprios: usam estes componentes. Se faltar algum, crie-o no tema e documente aqui.

| Componente | Regra |
| --- | --- |
| `ThemeGlossyWidget` | Base das peças com volume: degradê, reflexo, base mais escura e sombra. Recebe cor, raio, profundidade, `pressed` (afunda para a base de 1) e `hovered` (clareia 5%). |
| `ThemePressableWidget` | Interação das peças com volume: afunda e encolhe para 94% ao pressionar (`motionPress`), clareia sob o mouse, mostra a mão e o anel de foco verde-azulado de 3, e ativa com Enter e Espaço. É o único widget de tema com estado próprio, permitido pela development por ter estado simples. |
| `ThemeButtonWidget` | Botão de formulário: pílula de 48 só com o rótulo, sem ícone. Variantes: `primary` (amarela, uma por tela), `secondary` (verde-azulada, ligado ou escolhido) e `neutral` (branca). Quando desativado, fica cinza e não responde. Enquanto envia (`busy`), o botão principal mostra um spinner no lugar do rótulo, com a mesma cor e o mesmo tamanho; os demais só ficam desativados. Spinner só em botões; carregamento de conteúdo, listas ou textos usa `skeletonizer`. |
| `ThemeIconButtonWidget` | Botão de ação: círculo de 48 só com o ícone de 22, sem rótulo visível, com dica (tooltip) e nome acessível. |
| `ThemeTextFieldWidget` | Campo creme com rótulo e ícone antes do texto (prefixo). Não mostra requisitos nem contador antes da hora: a mensagem de erro aparece abaixo só quando o valor digitado está errado. A borda fica bege em repouso, verde-azulada no foco, verde com ✓ quando válido e coral com ! no erro, com a mensagem abaixo. Valide enquanto o jogador digita, só depois que há algo digitado, e mantenha o valor depois de uma falha. Campos de senha têm no sufixo o olho para mostrar e esconder a senha ("Mostrar senha" e "Esconder senha"), depois do ✓ ou do !. |
| `ThemeBackgroundWidget` | Exibe a arte local com `BoxFit.cover`, sem distorção. Céu durante a decodificação. A imagem é decorativa e fica fora da árvore de acessibilidade. |
| `ThemePanelWidget` | Painel de vidro com padding 24. Não coloque painel dentro de painel. |

**Botão de formulário ou de ação.** Botões dentro de formulários e painéis de escolha (Entrar, Cadastrar, Confirmar, Reenviar código, Voltar, Assinar VIP, as abas do login) usam `ThemeButtonWidget`, só com texto. Botões de ação soltos na tela (HUD do mapa, voltar, editar apelido, controles) usam `ThemeIconButtonWidget` ou `WorldControlButtonWidget`, só com ícone e nome acessível.

Componentes de jogo que seguem a mesma linguagem:
- botões circulares de ação do mapa (`WorldControlButtonWidget`), que afundam enquanto pressionados, pelo toque ou pela tecla equivalente;
- todos os botões redondos do HUD com 45 px e ícone de 21 px (`WorldHudConfig.buttonSize`);
- direcional (`WorldJoystickWidget`): só uma bolinha verde-azulada com o ícone `gamepadDirectional`, sem base, que acompanha também as teclas de direção;
- bolinha de ação dupla (`WorldActionButtonWidget`): verde-azulada com `arrowUp`, mesmo tamanho e mesma altura do direcional, no canto oposto; tocar pula, segurar alterna a corrida;
- buff (`WorldBuffWidget`): bolinha de vidro com borda verde-azulada e um ícone ou emoji, que entra com escala e some quando o efeito acaba; a corrida usa `personRunning`, e o humor mostra o emoji escolhido;
- tabela de humor (`MoodPickerWidget`): painel de vidro à direita com o título, o X de limpar, as abas de categoria por ícone e a grade de emojis rolável; segurar um emoji com tons abre a linha de tons dentro do painel; tocar fora fecha;
- card do personagem (`WorldPlayerCardWidget`): vidro com a face em círculo, o apelido, o nível com o ponto da cor do nível e a barra de XP amarela alta, com o XP escrito dentro;
- minimapa (`WorldMinimapWidget`): círculo de vidro com a área vista de cima e a seta amarela do personagem;
- cartões de skin com a face quadrada (`<número>_face.png`, cantos arredondados pelo jogo) e o nome embaixo, borda verde-azulada e selo ✓ verde quando escolhidos; skin VIP sem VIP ativo leva um cadeado amarelo no canto superior direito;
- apelido sobre a cena;
- tela de carregamento (`PreloadScreenWidget`) e splash (`AppSplashWidget`).

**Ícones:** Lucide no traço padrão, mais fino, pela fonte oficial em `assets/fonts/Lucide.ttf` e as constantes de `ThemeIconsConfig`, sempre `ink` sobre claro e branco sobre cor. Fechar usa `x`. Não use os ícones do Material. Ícones 3D próprios entram como imagens quando forem desenhados e aprovados.

## 09 • Telas

As artes de `assets/backgrounds/` têm 1664 × 936. Preserve a continuidade entre as telas com transições de opacidade. Para ler sobre áreas de alto contraste, aplique vidro só atrás do conteúdo e mantenha o resto da paisagem nítido.

- **Splash** — Na abertura, `bg_splash.png` inteira e centralizada sobre preto `#000000`, idêntica no splash nativo e no `AppSplashWidget`, até a inicialização terminar e o preload assumir.
- **Preload compartilhado** — Na abertura e nas trocas de tela, inclusive no retorno, use `PreloadScreen` com o mesmo painel da abertura. A sequência local é cidade, exterior e interior do observatório, voltando à cidade. Só avance o fundo ao iniciar outro preload. Alterne também a frase inicial. Durante a espera, mantenha a arte fixa. Reserve 1,4 s para um ciclo do brilho nas transições rápidas e aguarde a preparação real nas demoradas. Com movimento reduzido, dispense o tempo mínimo e o fade. Na parte inferior central, uma barra dourada sempre cheia de 360 × 28 e uma frase dividem um painel de vidro. A frase muda a cada 3,5 s, com transição de 600 ms e espaço reservado para a maior frase na escala de texto atual. A versão da compilação fica no canto inferior direito. Título, etapa e percentual reais ficam disponíveis para leitores de tela.
- **Login e criação da conta** — Em `bg_login.png`, mantenha o observatório à esquerda e o painel de vidro centralizado com o nome do jogo, as abas Entrar e Cadastrar, os campos e o botão principal. Não há botão de fechar o jogo: o app se fecha pelo sistema. A confirmação do e-mail usa o mesmo painel, sem abas.
- **Documentos no cadastro** — Duas caixas independentes de fundo claro, com borda bege e o check verde (`grass`) quando marcadas, que marcam e desmarcam direto. Ao lado, os títulos sem sublinhado e a seta de abertura da leitura. Use o preload compartilhado na ida e na volta. Na tela de leitura, mantenha o título acima do texto rolável, com “Voltar” e “Li e concordo” sempre à vista. Sem documento carregado, ofereça nova tentativa e mantenha o aceite indisponível.
- **Escolha seu personagem** — À esquerda, a prévia 3D da skin sobre o pedestal de `bg_character.png` com a cena 3D transparente. Fixe o centro do pedestal em 33% da largura e 77,5% da altura ao recortar a arte. Preserve a rotação e o zoom do avatar. No topo esquerdo, o botão circular de editar o apelido, o título "Olá, <apelido>!" e, só para conta VIP, o selo VIP amarelo; sem logo. À direita, ocupando metade da largura, o painel de vidro com o título, a grade de cartões de cinco colunas e o botão amarelo "Entrar". No canto inferior direito, abaixo do painel, o botão circular de voltar ao login.
- **VIP e troca de apelido** — Mesmo exterior `bg_login.png`, botão circular de voltar no topo esquerdo e um painel de vidro centralizado. Na tela VIP, sem VIP, o painel é a oferta (título "Seja VIP", vantagens com ✓ verde-azulado, valor em destaque e o botão amarelo "Assinar VIP", que antes pede "Peça a um adulto responsável"); com VIP, é a situação (dias para renovar ou para terminar, data, valor e o botão de cancelar a assinatura ou voltar a renovar). Na troca de apelido, o painel mostra o apelido atual, a regra ou a data da próxima troca e o campo com o botão de trocar. Ao voltar, a escolha de personagem recebe a conta atualizada.
- **Revisão de animações em desenvolvimento** — Use a prévia 3D do observatório. Mantenha a área de arraste livre à esquerda e agrupe navegação entre skins, animação ativa, pausa, velocidade e repetição num painel de vidro à direita. O painel tem rolagem própria quando necessário.
- **HUD do mapa** — No superior esquerdo, o card do personagem e, abaixo, os buffs ativos (a corrida). No superior direito, empilhados, o minimapa, o menu e os emotes; menu e emotes abrem para a esquerda. No inferior esquerdo, a bolinha do direcional; no inferior direito, a bolinha de ação dupla (pular e correr), do mesmo tamanho e alinhada com ela. O centro fica livre para o mundo. O apelido fica sobre o personagem, não no HUD. Teclado e toque passam pela mesma ponte (`WorldInputService`), e a tela mostra o que o teclado aperta.

## 10 • Fluxos

- **Fluxo principal:** splash → login ou cadastro → carregamento do jogo (modelos, retratos e recursos pesados, uma vez por abertura) → Escolha seu personagem → carregamento de cena → mapa.
- **Apelido e VIP:** em Escolha seu personagem, o botão de editar abre a troca de apelido (com VIP) ou a tela de assinar o VIP (sem VIP); o selo VIP abre a situação da assinatura. As duas voltam para Escolha seu personagem.
- **Saída:** no mapa, tocar em “Escolher personagem” abre a pergunta “Deseja mesmo sair?”. “Não” ou fechar o diálogo mantém o jogador no mapa. “Sim” inicia os 10 segundos de contagem. Um aviso de vidro no centro superior mostra “Saindo em 10...” até “Saindo em 01...”, com um X ao lado para cancelar a saída imediatamente. Tocar em “Escolher personagem” durante a contagem não abre outra confirmação nem reinicia o tempo. Ao terminar, o jogo volta à seleção de personagem. Nela, o botão de voltar leva ao login. O app se fecha pelo sistema.
- **Overlays:** são feitos em Flutter, com SafeArea, Semantics e foco por teclado. O three_js cuida do mundo e da câmera.
- **HUD:** não deve ser reconstruído a cada quadro. Só o apelido acompanha a posição do personagem, e só quando ela muda.
- **Comunidade:** só apelidos, sem nome real, mensagens privadas ou ranking que humilhe. As regras de chat e moderação ficam na business (seção 6).

## 11 • Escrita

- pt-BR, frases curtas e verbos concretos: "Entrar", "Cadastrar", "Trocar apelido".
- Fale com o jogador de igual para igual, como um colega mais velho: direto, gentil e animado na medida.
- Evite diminutivos, tom de professor, culpa, ameaças e excesso de exclamações (no máximo uma por tela).
- Use o mesmo nome para a mesma coisa em todo o jogo: apelido, skin, personagem, VIP.
- Os textos ficam nos arquivos `*_texts_config.dart`.

## 12 • Como implementar uma tela

**Antes de editar:** leia este documento e o código de `lib/core/theme/`. Se o pedido contrariar este documento, avise antes de implementar.

- **Dependências e arquitetura:**
  - Use `material_ui`, nunca `package:flutter/material.dart`.
  - Não adicione bibliotecas de UI, fontes remotas ou outra biblioteca de estado.
  - Siga as convenções da development: cubit por caso de uso, sem `=>`, parâmetros nomeados obrigatórios, sem comentários e `StatefulWidget` só em telas.
- **Valores:**
  - Cores, tamanhos, tipografia, durações e curvas vêm de `lib/core/theme/configs/` ou do config da feature.
  - Não escreva cores, tamanhos, durações ou estilos soltos nas telas.
  - Um valor novo do tema entra no config do tema e neste documento.
- **Componentes:**
  - Monte com `ThemePanelWidget`, `ThemeButtonWidget`, `ThemeIconButtonWidget`, `ThemeTextFieldWidget` e `ThemeGlossyWidget`.
  - Se faltar um componente, crie-o em `lib/core/theme/widgets/` no mesmo estilo e documente-o aqui.
  - Widgets de feature recebem dados e callbacks pelo construtor.
- **Composição:**
  - Uma ação principal por tela (pílula amarela).
  - No máximo quatro camadas (seção 03) e um painel por assunto.
  - Use área segura, margem de 24 e alvo de toque de 48.
  - Só paisagem 16:9. Se não couber, use rolagem dentro do painel; nunca encolha a tela inteira.
- **Cena 3D:** o three_js desenha o mundo e a câmera; overlays e HUD são Flutter, com Semantics e foco por teclado.

## 13 • Aceite de uma tela

- [ ] Compare com os pilares da seção 01: a tela está limpa, com vidro sobre o mundo, uma ação principal e nada infantil ou dividido por gênero?
- [ ] Toque, mouse e teclado dão resposta imediata (afundar, clarear, anel de foco).
- [ ] Nada salta: painéis entram e saem com fade, controles mantêm tamanho e posição em todos os estados.
- [ ] Ao trocar de personagem, a prévia e o ✓ mudam juntos. O cadeado e a mensagem explicam uma escolha bloqueada.
- [ ] Os pés repousam sobre o pedestal na posição inicial e o rosto fica livre do cabeçalho.
- [ ] A barra de carregamento mantém a largura e a posição ao alternar frases e a versão continua legível sobre a cidade.
- [ ] Confira 960 × 540 e 1280 × 720 (e 844 × 390 no celular), com fonte em 100% e 130%.
- [ ] Teste o toque, a ordem de foco por Tab, Enter e Espaço, voltar e os nomes acessíveis.
- [ ] Teste o erro de validação, o toque duplo (sem enviar duas vezes) e o movimento reduzido.
- [ ] Cubra os estados relevantes: carregando, erro recuperável, desativado, bloqueado e sucesso.
- [ ] Rode `fvm dart format lib test`, `fvm flutter analyze` e `fvm flutter test`, com testes de interação para as ações principais.
- [ ] Se puder, faça uma captura por teste de widget (sem rodar o app do responsável) e compare com este documento.
- [ ] Meça em aparelho real, em profile, com o vidro ligado, para conferir o custo do desfoque.
- [ ] Na entrega, informe os arquivos alterados, os testes que passaram e as diferenças visuais que restaram.

## 14 • Pendências de implementação

O documento já descreve estes pontos; o código ainda não:

1. Véu `ink` translúcido atrás do diálogo de saída, como camada 4.
2. Cartões de skin com o `ThemePressableWidget` (afundar, clarear e anel de foco).
3. Sons curtos de toque e de sucesso, quando a identidade sonora entrar.
