# SkooLand • Design (UI e UX)

Fonte da verdade da interface do SkooLand: direção visual, cores, tipografia, geometria, componentes, estados, fluxos e o roteiro para implementar telas. A business vem antes deste documento; a development e as skills vêm depois. Os valores vivem no código, em `lib/core/theme/` (paleta, cores, tamanhos, tipografia e componentes), e este documento explica como usá-los. Para mudar uma cor, um tamanho ou um estilo, mude o config do tema e atualize este documento.

## 01 • Direção

SkooLand é uma cidade jogável. A interface tem cara de jogo, não de aplicativo: é alegre, com cores vivas e muito branco, mas sem ser exageradamente infantil, porque o público tem de 9 a 15 anos.

A cidade dá cor ao jogo. O vidro separa a tarefa do cenário e o amarelo orienta o próximo toque. Meninos e meninas encontram a mesma paleta, os mesmos controles e o mesmo tom de voz. Os personagens expressam estilos diferentes sem dividir o jogo por cores ou estereótipos. Use o sol, as flores e o avião de papel da própria arte como pontos de interesse. Deixe o céu e a água livres de ornamentos adicionais.

A primeira leitura de cada tela responde a três perguntas:
- Onde estou?
- O que posso fazer agora?
- O que aconteceu quando toquei?

Linguagem visual:
- **Peças com volume:** botões, ícones e selos têm acabamento acetinado. Têm degradê do tom claro, em cima, para o tom-base, reflexo suave na metade de cima, base mais escura do mesmo tom que dá profundidade, sombra suave e nenhum contorno escuro.
- **Painéis de vidro:** branco translúcido com desfoque do que está atrás, borda branca fina e sombra suave.
- **Campos:** creme com borda grossa, rótulo e ícone antes do texto.
- **Proporções contidas:** sem tipografia inflada, sem moldura dentro de moldura, sem confete permanente nem brilho piscando. O entusiasmo vem do mundo, dos personagens e do que o jogador faz.
- **Uma ação principal por tela:** a pílula amarela.

## 02 • Cor

Tons-base em `ThemePaletteConfig`, papéis em `ThemeColorsConfig`. A paleta é a mesma da cena 3D: o mundo deriva desses tons.

| Papel | Token | Valor | Uso |
| --- | --- | --- | --- |
| Texto | `ink` | #1B2A4E | títulos, rótulos, ícones sobre claro e contornos da cena |
| Texto de apoio | `inkSoft` | #4B587A | legendas e dicas |
| Ação principal | `primary` (sunshine) | #FFC21A | uma ação dominante por tela, com texto `ink` |
| Seleção e ativo | `secondary` (lagoon) | #00847A | aba ou opção escolhida, botão ligado, foco e borda de seleção, com texto branco |
| Neutro | `white` | #FFFFFF | botões secundários e superfícies |
| Superfície creme | `surface` (cream) | #FFFBF2 | campos e fundos sólidos |
| Borda de campo | `rim` (beige) | #EADFC8 | campo em repouso |
| Sucesso | `grass` | #86CF5B | campo válido e selo de seleção |
| Erro | `coral` | #FF6B5E | campo com erro e ação destrutiva |
| Destaque extra | `lilac` | #A77BF3 | identidade e conquistas |
| Céu | `sky` e `skyDeep` | #BFE6FF e #7CCBF5 | fundos de tela e da cena |
| Desativado | `disabled` e `onDisabled` | #E4DED6 e #6E6470 | qualquer controle desativado |

**Contraste.** No mínimo 4,5:1 para texto comum e 3:1 para texto grande e contornos funcionais. O teste `theme_contrast_service_test` cobre os pares do tema. Nunca comunicar estado só pela cor: use também ícone ou texto, como ✓, ! ou o nome do nível.

**Vidro.** O painel faz o recorte com raio 26, aplica desfoque sigma 18 e preenche de branco com alfa 0,72. A borda é branca com alfa 0,9 e 1,5 de espessura, e a sombra é `ink` com alfa 0,18, deslocamento (0, 6) e blur 18. Agrupe as ações num painel só e evite vidros sobrepostos. Se o desfoque pesar no aparelho, a alternativa é vidro sem desfoque, com o mesmo branco translúcido.

**Nome sobre a cena.** O apelido acima do personagem é branco com sombra preta (`nameplate`), legível sobre qualquer fundo.

## 03 • Tipografia

Nunito, fonte variável embutida, com pesos pelo eixo `wght`. Estilos em `ThemeTypographyConfig`.

| Estilo | Tamanho | Peso | Uso |
| --- | --- | --- | --- |
| `title` | 24 | 900 | título da tela ou do painel |
| `display` | 22 (30 no logo) | 900 | logo e números de destaque |
| `subtitle` | 17 | 800 | seção, grupo e frases do carregamento |
| `label` | 15 | 900 | botões e rótulos |
| `body` | 15 | 600 | instruções e mensagens |
| `caption` | 12,5 | 700 | dicas, legendas, nomes nos cartões e versão do jogo |
| `nameplate` | 15 | 900 | apelido sobre a cena, branco com sombra preta |

Use frases curtas, em caixa de frase, com no máximo uns 60 caracteres por linha. Respeite a ampliação de fonte do sistema.

## 04 • Geometria e tela

- **Espaçamento** (`ThemeSizesConfig`): 4, 8, 12, 16, 24 e 32.
- **Cantos:** 10 em blocos pequenos, 16 em campos e cartões, 22 em blocos grandes e 26 em painéis. A pílula serve para botões.
- **Toque:** área mínima de 48 × 48 para qualquer ação. Botões têm 48 de altura e ícones têm 22.
- **Tela:** só paisagem, otimizada para 16:9. No macOS a janela abre em 1280 × 720, com mínimo de 960 × 540.
- **Conferência:** confira cada tela em 960 × 540 e 1280 × 720 e, no celular, em 844 × 390. Se o conteúdo não couber, use rolagem dentro do painel. Nunca encolha a tela inteira.
- **Área segura** — O cenário vai até a borda da tela. Conteúdo interativo dentro da SafeArea com margem de 24.

## 05 • Componentes

Ficam em `lib/core/theme/widgets/`. As telas não desenham botões, campos ou painéis próprios: usam estes componentes. Se faltar algum, crie-o no tema e documente aqui.

| Componente | Regra |
| --- | --- |
| `ThemeGlossyWidget` | Base das peças com volume: degradê, reflexo, base mais escura e sombra. Recebe cor, raio e profundidade. |
| `ThemeButtonWidget` | Botão de formulário: pílula de 48 só com o rótulo, sem ícone. Variantes: `primary` (amarela, uma por tela), `secondary` (verde-azulada, ligado ou escolhido) e `neutral` (branca). Quando desativado, fica cinza e não responde. |
| `ThemeIconButtonWidget` | Botão de ação: círculo de 48 só com o ícone de 22, sem rótulo visível, com dica (tooltip) e nome acessível. |
| `ThemeTextFieldWidget` | Campo creme com rótulo e ícone antes do texto (prefixo). Não mostra requisitos nem contador antes da hora: a mensagem de erro aparece abaixo só quando o valor digitado está errado. A borda fica bege em repouso, verde-azulada no foco, verde com ✓ quando válido e coral com ! no erro, com a mensagem abaixo. Valide enquanto o jogador digita, só depois que há algo digitado, e mantenha o valor depois de uma falha. |
| `ThemeBackgroundWidget` | Exibe a arte local com `BoxFit.cover`, sem distorção. Céu durante a decodificação. A imagem é decorativa e fica fora da árvore de acessibilidade. |
| `ThemePanelWidget` | Painel de vidro com padding 24. Não coloque painel dentro de painel. |

**Botão de formulário ou de ação.** Botões dentro de formulários e painéis de escolha (Entrar, Criar conta, Confirmar, Reenviar código, Voltar, Fechar, Entrar em SkooLand, as abas do login) usam `ThemeButtonWidget`, só com texto. Botões de ação soltos na tela (HUD do mapa, voltar ao login na seleção, controles) usam `ThemeIconButtonWidget` ou `WorldControlButtonWidget`, só com ícone e nome acessível.

Componentes de jogo que seguem a mesma linguagem:
- botões circulares de ação do mapa (`WorldControlButtonWidget`);
- joystick de vidro com pino verde-azulado;
- cartões de skin com a face quadrada (`<número>_face.png`, cantos arredondados pelo jogo) e o nome embaixo, borda verde-azulada e selo ✓ verde quando escolhidos; skin VIP sem VIP ativo leva um cadeado amarelo no canto superior direito;
- apelido sobre a cena;
- tela de carregamento (`PreloadScreenWidget`).

**Ícones:** por enquanto, os do Material na versão arredondada (`_rounded`). Ícones 3D próprios entram como imagens quando forem desenhados e aprovados.

## 06 • Telas

As três artes de `assets/backgrounds/` têm 1664 × 936. Preserve a continuidade entre as telas com transições de opacidade. Para ler sobre áreas de alto contraste, aplique vidro só atrás do conteúdo e mantenha o resto da paisagem nítido.

- **Preload compartilhado** — Na abertura e nas trocas de tela, inclusive no retorno, use `PreloadScreen` com o mesmo painel da abertura. A sequência local é cidade, exterior e interior do observatório, voltando à cidade. Só avance o fundo ao iniciar outro preload. Alterne também a frase inicial. Durante a espera, mantenha a arte fixa. Reserve 1,4 s para um ciclo do brilho nas transições rápidas e aguarde a preparação real nas demoradas. Com movimento reduzido, dispense o tempo mínimo e o fade. Na parte inferior central, uma barra dourada sempre cheia de 360 × 28 e uma frase dividem um painel de vidro. A frase muda a cada 3,5 s, com transição de 600 ms e espaço reservado para a maior frase na escala de texto atual. A versão da compilação fica no canto inferior direito. Título, etapa e percentual reais ficam disponíveis para leitores de tela.
- **Login e criação da conta** — Em `bg_login.png`, mantenha o observatório à esquerda e o painel de vidro centralizado com o nome do jogo, as abas Entrar e Criar conta, os campos e o botão principal. O botão Fechar fica no fim do painel e não aparece no iOS. A confirmação do e-mail usa o mesmo painel, sem abas.
- **Documentos no cadastro** — Duas caixas independentes com títulos sublinhados e indicação de abertura. Use o preload compartilhado na ida e na volta. Na tela de leitura, mantenha o título acima do texto rolável, com “Voltar” e “Li e concordo” sempre à vista. Sem documento carregado, ofereça nova tentativa e mantenha o aceite indisponível.
- **Escolha seu personagem:** à esquerda, a prévia 3D da skin sobre o pedestal de `bg_character.png` com a cena 3D transparente. Fixe o centro do pedestal em 33% da largura e 77,5% da altura ao recortar a arte. Preserve a rotação e o zoom do avatar; no topo esquerdo, o botão circular de voltar ao login, o título "Olá, <apelido>!", o botão circular de editar o apelido e, só para conta VIP, o selo VIP amarelo; sem logo; à direita, ocupando metade da largura, o painel de vidro com o título, a grade de cartões de cinco colunas e o botão amarelo "Entrar em SkooLand".
- **VIP e troca de apelido** — Mesmo exterior `bg_login.png`, botão circular de voltar no topo esquerdo e um painel de vidro centralizado. Na tela VIP, sem VIP, o painel é a oferta (título "Seja VIP", vantagens com ✓ verde-azulado, valor em destaque e o botão amarelo "Assinar VIP", que antes pede "Peça a um adulto responsável"); com VIP, é a situação (dias para renovar ou para terminar, data, valor e o botão de cancelar a assinatura ou voltar a renovar). Na troca de apelido, o painel mostra o apelido atual, a regra ou a data da próxima troca e o campo com o botão de trocar. Ao voltar, a escolha de personagem recebe a conta atualizada.
- **HUD do mapa:** joystick no canto inferior esquerdo; correr, pular e emotes no inferior direito; botões de sistema no superior direito, incluindo o de escolher personagem. O apelido fica sobre o personagem, não no HUD.

## 07 • Estados, movimento e escrita

| Situação | Comportamento |
| --- | --- |
| Toque | Resposta visual imediata, sem esperar a rede e sem mudar a largura do controle. |
| Enviando | Desative o reenvio e mantenha o espaço do controle. Para esperas longas, diga o que está acontecendo. |
| Erro recuperável | Mensagem perto da causa, em frase curta e concreta, preservando o que o jogador digitou. |
| Desativado | Explique a condição junto ao controle. |
| Carregamento | Um reflexo claro percorre a barra em 1,4 s por ciclo. A largura permanece fixa mesmo quando uma etapa demora. A conclusão real inicia a saída sem espera artificial. |
| Sucesso | Siga para o próximo passo, sem confete permanente. |

**Movimento:**
- Trocas de seleção e de estado: 160 ms (`motionShort`).
- Saída das telas de carregamento: 450 ms.
- Prefira opacidade e deslocamentos curtos, sem saltos elásticos, desfoque animado ou brilho contínuo fora do carregamento.
- Com movimento reduzido ligado, o reflexo para e as trocas são imediatas.

**Escrita:** pt-BR, com frases curtas e verbos concretos, como "Entrar em SkooLand" e "Criar conta". Evite diminutivos, culpa, ameaças e excesso de exclamações. Os textos ficam nos arquivos `*_texts_config.dart`.

## 08 • Fluxos

- **Fluxo principal:** carregamento inicial → login ou criação da conta → Escolha seu personagem → carregamento de cena → mapa.
- **Apelido e VIP:** em Escolha seu personagem, o botão de editar abre a troca de apelido (com VIP) ou a tela de assinar o VIP (sem VIP); o selo VIP abre a situação da assinatura. As duas voltam para Escolha seu personagem.
- **Saída:** no mapa, tocar em “Escolher personagem” abre a pergunta “Deseja mesmo sair?”. “Não” ou fechar o diálogo mantém o jogador no mapa. “Sim” inicia os 10 segundos de contagem. Um aviso de vidro no centro superior mostra “Saindo em 10...” até “Saindo em 01...”, com um X ao lado para cancelar a saída imediatamente. Tocar em “Escolher personagem” durante a contagem não abre outra confirmação nem reinicia o tempo. Ao terminar, o jogo volta à seleção de personagem. Nela, o botão de voltar leva ao login. No login, o botão Fechar encerra o app.
- **Overlays:** são feitos em Flutter, com SafeArea, Semantics e foco por teclado. O three_js cuida do mundo e da câmera.
- **HUD:** não deve ser reconstruído a cada quadro. Só o apelido acompanha a posição do personagem, e só quando ela muda.
- **Comunidade:** só apelidos, sem nome real, mensagens privadas ou ranking que humilhe. As regras de chat e moderação ficam na business (seção 6).

## 09 • Como implementar uma tela

**Antes de editar:** leia este documento e o código de `lib/core/theme/`. Se o pedido contrariar este documento, avise antes de implementar.

- **Dependências e arquitetura:**
  - Use `material_ui`, nunca `package:flutter/material.dart`.
  - Não adicione bibliotecas de UI, fontes remotas ou outra biblioteca de estado.
  - Siga as convenções da development: cubit por caso de uso, sem `=>`, parâmetros nomeados obrigatórios, sem comentários e `StatefulWidget` só em telas.
- **Valores:**
  - Cores, tamanhos, tipografia e durações vêm de `lib/core/theme/configs/` ou do config da feature.
  - Não escreva cores, tamanhos ou estilos soltos nas telas.
  - Um valor novo do tema entra no config do tema e neste documento.
- **Componentes:**
  - Monte com `ThemePanelWidget`, `ThemeButtonWidget`, `ThemeIconButtonWidget`, `ThemeTextFieldWidget` e `ThemeGlossyWidget`.
  - Se faltar um componente, crie-o em `lib/core/theme/widgets/` no mesmo estilo e documente-o aqui.
  - Widgets de feature recebem dados e callbacks pelo construtor.
- **Composição:**
  - Uma ação principal por tela (pílula amarela).
  - Use área segura, margem de 24 e alvo de toque de 48.
  - Só paisagem 16:9. Se não couber, use rolagem dentro do painel; nunca encolha a tela inteira.
- **Cena 3D:** o three_js desenha o mundo e a câmera; overlays e HUD são Flutter, com Semantics e foco por teclado.

## 10 • Aceite de uma tela

- [ ] Ao trocar de personagem, a prévia e o ✓ mudam juntos. O cadeado e a mensagem explicam uma escolha bloqueada.
- [ ] Confira se os pés repousam sobre o pedestal na posição inicial e se o rosto fica livre do cabeçalho.
- [ ] Confira se a barra mantém a largura e a posição ao alternar frases e se a versão continua legível sobre a cidade.

- [ ] Compare com este documento.
- [ ] Confira 960 × 540 e 1280 × 720 (e 844 × 390 no celular), com fonte em 100% e 130%.
- [ ] Teste o toque, a ordem de foco por Tab, Enter e Espaço, voltar e os nomes acessíveis.
- [ ] Teste o erro de validação, o toque duplo (sem enviar duas vezes) e o movimento reduzido.
- [ ] Cubra os estados relevantes: carregando, erro recuperável, desativado e sucesso.
- [ ] Rode `fvm dart format lib test`, `fvm flutter analyze` e `fvm flutter test`, com testes de interação para as ações principais.
- [ ] Se puder, faça uma captura por teste de widget (sem rodar o app do responsável) e compare com este documento.
- [ ] Meça em aparelho real, em profile, com o vidro ligado, para conferir o custo do desfoque.
- [ ] Na entrega, informe os arquivos alterados, os testes que passaram e as diferenças visuais que restaram.
