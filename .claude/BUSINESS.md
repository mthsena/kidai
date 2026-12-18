# SkooLand — Documento Master

**Versão 1.0.0 \| Mundo: SkooLand \| Brasil · pt-BR \| Android e iOS**

## 1. Visão e princípios

SkooLand é um jogo educativo e social multiplayer 3D. O jogo e a cidade onde ele se passa têm o mesmo nome: SkooLand é uma cidade acolhedora onde crianças exploram, escolhem seu personagem, convivem e aprendem jogando. Não é uma plataforma de cursos. Público-alvo principal de 9 a 15 anos, podendo alcançar idades próximas, com conteúdo e proteção adequados à idade. A arte, os textos e a interface falam com essa faixa: maduros o bastante para pré-adolescentes, sem visual de primeira infância.

**Quality First. Content Later.** Priorizar arte, personagens, fluidez, acessibilidade, diversão e estabilidade antes de volume de conteúdo. Segurança e privacidade são requisitos desde o início. O MVP deve ser pequeno, consistente e expansível. Não prometer ausência absoluta de latência ou travamentos: medir e corrigir.

## 2. Mundo e gameplay

Uma cidade compacta, em cartoon 3D, câmera livre em terceira pessoa, sem pixel art. A praça central contém lago, jardim, mural, bancos, caminhos e vegetação. É o espaço para descansar, ouvir música, conversar pelo chat global, socializar e duelar. Água, folhas e personagens têm animações suaves; evitar excesso de estímulos. Os seis institutos ficam ao redor da praça; cada um tem exterior e interior próprios.

| Instituto  | Conteúdo                                                  |
|------------|-----------------------------------------------------------|
| Matemática | Lógica, números, geometria e problemas                    |
| Inglês     | Vocabulário, compreensão e comunicação                    |
| Tecnologia | Programação, IA, lógica computacional e cidadania digital |
| Finanças   | Planejamento, poupança e consumo consciente               |
| Filosofia  | Ética, empatia, reflexão e pensamento crítico             |
| Ciências   | Natureza, corpo humano, espaço e experimentação           |

Não há laboratório separado: atividades práticas e experimentos pertencem aos institutos. Desafios exclusivamente solo ou dupla; nunca trio. Convites estruturados de aceitar/recusar, sem mensagens privadas. A dupla recebe mais XP que o solo, mediante contribuição efetiva. Conteúdo inicial reduzido, com pelo menos uma atividade representativa por instituto e validação das duas modalidades.

## 3. Personagens e skins

Pilar prioritário. O jogador escolhe um personagem predefinido, chamado skin. A skin é um modelo completo, com corpo, rosto, cabelo, roupa e calçados já definidos; não se montam peças nem se trocam cores. A skin é escolhida na tela "Escolha seu personagem", com prévia imediata, sempre antes de entrar no mapa; dentro do jogo não se muda a aparência. A escolha fica salva e é sincronizada com os outros jogadores.

**Conta e personagem.** A conta é o personagem: não há criação nem exclusão de personagem à parte. O cadastro pede apelido, e-mail, senha e o sexo, escolhido só pelos botões Menino e Menina, sem rótulo nem explicação. Ao cadastrar, o jogo envia ao e-mail um código de 6 dígitos; o cadastro só é concluído quando o jogador digita o código certo, e sem confirmação a conta não existe. O login é com e-mail e senha; o painel do login e do cadastro tem o título "Olá, Visitante!" e, no rodapé, "SkooLand" à esquerda e "Versão: <versão>" à direita, sem avisos de demonstração ou de contas de teste (as contas de teste do stag continuam funcionando, só não aparecem). A versão não aparece mais no carregamento. O e-mail é único. O sexo não muda depois, e a conta só vê e usa as skins do mesmo sexo (`boy_*` ou `girl_*`). A conta nunca é apagada pelo jogo. O fluxo é: splash → carregamento inicial → login ou criação da conta (o botão gira enquanto a escolha de personagem monta) → Escolha seu personagem → Entrar (o botão gira enquanto o mapa monta) → mapa.

- **Documentos do cadastro** — O cadastro tem uma única caixa, que começa desmarcada, ao lado da frase "Você deve concordar com os Termos de uso e Políticas de privacidade para continuar."; os dois nomes ficam destacados e cada um abre a leitura do seu documento. A caixa marca e desmarca os dois aceites de uma vez, direto, sem obrigar a leitura; “Li e concordo” na leitura aceita aquele documento, e a caixa só aparece marcada com os dois aceitos. Não há mensagem extra pedindo a leitura. Voltar mantém os dados e as escolhas. É possível desmarcar. O cadastro só avança para o código com os dois aceites. As escolhas valem para a tentativa de cadastro atual. Os textos locais de `assets/documents/` são provisórios e identificados como demonstração. Substituir pelas versões revisadas antes do lançamento.

- **Escolha seu personagem** (layout em `.claude/DESIGN.md`, seção 06): é só a seleção de skin para entrar. No centro, a prévia 3D da skin escolhida sobre o pedestal ilustrado do observatório, já com a última skin usada. Arrastar a prévia para os lados gira o personagem para vê-lo de todos os ângulos. Para trocar de skin, só as setas (chevron) dos dois lados do personagem, perto dele, que aparecem apenas do lado em que há mais skins para avançar ou voltar; a skin nova aparece de frente. O carrossel passa por todas as skins do sexo da conta, grátis e VIP; uma skin VIP sem assinatura mostra o aviso e o Entrar leva à tela do VIP. Embaixo, centralizado e com a mesma margem dos botões do topo, mais largo que os botões redondos, o botão "Entrar" salva a skin e entra no jogo. No canto superior esquerdo, o botão de editar o apelido antes de "Olá, <apelido>!", sem o nome do jogo. No canto superior direito, o botão do VIP (só para conta VIP) ao lado do botão redondo "Seus personagens" (ícone `users`, o mesmo do botão do mapa que volta para esta tela) abre, por cima da tela, o painel "Seus personagens" com as abas Grátis e VIP e a lista horizontal de cartões das skins do sexo da conta, num painel de tamanho fixo que não muda ao trocar de aba; o jogador marca uma e toca em "Escolher", e o painel fecha mostrando a skin escolhida na prévia ("Voltar" ou tocar fora fecha sem mudar). Aba sem skins mostra "Nenhum personagem aqui." (hoje a aba VIP). No canto inferior direito, o botão de voltar ao login, que pergunta "Deseja mesmo sair?" com "Não" e "Sim" antes de sair.
- **Nomes das skins:** cada skin tem um nome genérico do seu estilo (por exemplo Gamer, Despojado, Rico, Nerd, Esportivo), sem nomes próprios; o nome aparece no cartão.
- **Retratos:** cada cartão mostra a face da skin, `<número>_face.png`, presente em toda pasta `characters` que guarda imagens da skin: o original em `.claude/artifacts/characters/<sexo>/` e a cópia usada pelo jogo em `assets/characters/<sexo>/`. A face é uma imagem quadrada (256 × 256) fornecida pelo responsável, com o rosto completo. Os cantos arredondados são feitos pelo jogo. As pastas de ferramentas em `resources/` (blender, tripo e mixamo) guardam só modelos e animações. Enquanto o retrato não chega, o cartão mostra só a cor e o nome.
- **Apelido:** informado na criação da conta. De 3 a 16 caracteres, só letras sem acento (A–Z, a–z) e underscore (`_`), sem números, espaços ou outros símbolos. É único no servidor, sem diferenciar maiúsculas de minúsculas. Bloquear palavrões e termos ofensivos. No mundo, o apelido aparece acima da cabeça do personagem, preso ao topo da cabeça do esqueleto para acompanhar a animação, em branco com sombra preta para se destacar sobre qualquer fundo; o nome da skin não aparece no mundo. Só pode ser trocado por conta VIP, no máximo uma vez a cada 3 meses (etapa 11); o apelido antigo fica livre.
- **Campos do cadastro e do login:** não mostram requisitos nem contadores de caracteres antes da hora. A mensagem de erro aparece abaixo do campo só quando o que foi digitado está errado (tamanho mínimo, formato, símbolos, já em uso etc.).
- Até o login real (etapa 18), o login é uma tela visual sem servidor: nenhum e-mail é enviado, a tela de confirmação mostra o código de demonstração, e a unicidade do apelido e do e-mail vale só no aparelho. Na etapa 18, o código passa a ser enviado de verdade pelo Supabase Auth. No ambiente stag existem as contas de teste `menino@menino.com` (senha `menino`, apelido Menino) e `menina@menina.com` (senha `menina`, apelido Menina), e o login abre com a conta do menino já preenchida.
- **Conta guardada no aparelho** (etapa 10, até o Supabase da etapa 19): as contas confirmadas ficam guardadas no cofre seguro do sistema pelo pacote `flutter_secure_storage` (Keychain no macOS e no iOS, armazenamento criptografado no Android), com e-mail, sexo, apelido, última skin, humor e tom de pele dos emojis. A senha nunca é guardada em texto: fica só o hash SHA-256 da senha com um sal aleatório próprio de cada conta (pacote `crypto`). Cadastros sem confirmação não são guardados. Ao reabrir o app, as contas, os apelidos em uso e a última skin continuam valendo; elas valem só naquele aparelho até a etapa 19.
- **Saída do jogo:** no mapa, tocar em “Escolher personagem” abre a pergunta “Deseja mesmo sair?”. “Não” ou fechar o diálogo mantém o jogador no mapa. “Sim” inicia os 10 segundos de contagem. Um aviso de vidro no centro superior mostra “Saindo em 10...” até “Saindo em 01...”, com um X ao lado para cancelar a saída imediatamente. Tocar em “Escolher personagem” durante a contagem não abre outra confirmação nem reinicia o tempo. Ao terminar, o jogo volta à seleção de personagem. Nela, o botão de voltar leva ao login. No login, o botão Fechar encerra o app. No iOS o sistema não permite que o app se feche, então lá o botão Fechar não aparece.

**Skins grátis, skins VIP e assinatura VIP.** Há skins grátis e skins VIP. Qualquer conta escolhe livremente entre as skins grátis do seu sexo a cada entrada. As skins VIP, a troca de apelido e o humor com dois emojis só ficam liberados com a assinatura VIP, de R$ 17,90 por mês com renovação automática; sem VIP ativo, as skins VIP aparecem bloqueadas e a conta volta para uma skin grátis. Por enquanto todas as skins do catálogo são grátis e nenhuma é VIP (não há créditos do Tripo para gerar skins novas); o catálogo já aceita marcar uma skin como VIP. Regras aprovadas para a etapa 11:

- **Pagamento simulado:** até a etapa 35 não há cobrança real. O VIP é ativado por um "VIP de teste". A cobrança pelas lojas (Apple e Google) entra na etapa 35, depois da revisão legal e das regras das lojas para o público infantil e para assinaturas.
- **Assinatura:** o VIP vale por um mês a partir da ativação e renova sozinho a cada mês. Cancelar desliga a renovação e mantém o VIP até o fim do mês já pago; depois disso o VIP acaba. Ficam guardados na conta, no cofre do aparelho: fim do período pago, se renova e data da última troca de apelido.
- **Perda do VIP:** as skins VIP aparecem com cadeado e não podem ser escolhidas. Se a skin atual for VIP, a conta volta para a primeira skin grátis do seu sexo.
- **Troca de apelido:** na tela Escolha seu personagem, o topo mostra "Olá, <apelido>!" com o botão de editar logo antes. Para conta VIP, o botão abre o formulário de troca de apelido; sem VIP, abre a tela de assinar o VIP. Só funciona com VIP ativo, no máximo uma vez a cada 3 meses (contados do calendário, a partir da última troca; a primeira troca é liberada na hora). O novo apelido segue as regras do cadastro, e o antigo fica livre.
- **Tela VIP:** sem VIP, é a oferta simples, com as vantagens, o valor e o botão "Assinar VIP". Com VIP, mostra a situação da assinatura: quantos dias faltam para renovar (ou para terminar, se cancelada), a data, o valor e o botão de cancelar a assinatura (ou de voltar a renovar). Para conta VIP, a tela é aberta pelo selo VIP ao lado do apelido; esse selo só aparece com VIP ativo.
- **Responsáveis:** ainda não existe conta de responsável. Ativar o VIP de teste pede antes a confirmação "Peça a um adulto responsável", como marcador. O controle real dos responsáveis entra com a revisão legal (seção 8).

Skins VIP são só visuais: nunca dão vantagem em aprendizado, XP ou duelos.

Cada sexo tem uma skin base, `boy_00` e `girl_00`, que não é selecionável nem entra no app: serve só de referência de estilo, criação e animações, e seus arquivos (imagem, face e GLB) ficam em `.claude/artifacts/characters/<sexo>/00*`. O catálogo inicial gratuito selecionável tem 8 skins: 4 meninos (`boy_01` a `boy_04`) e 4 meninas (`girl_01` a `girl_04`), com aparências diversas. A numeração antiga mudou assim, nos dois sexos: o 01 virou a base 00, o 03 virou 01 e o 05 virou 03; o 02 e o 04 ficaram iguais. Cada gênero varia:

- **Tom de pele:** negra, parda, morena e branca, mais uma quinta aparência de outra origem, como traços indígenas ou asiáticos.
- **Cabelo:** tipo (crespo, cacheado, ondulado ou liso) e penteado.
- **Rosto e altura**, sempre com aparência de 12 anos (todas as skins têm a mesma idade; o público continua de 9 a 15 anos).
- **Estilo e cor:** cada skin tem um estilo de roupa próprio e atual (casual, esportivo, skatista, gamer, explorador, artístico, urbano, estudioso etc.) e uma cor dominante própria. No catálogo, duas skins não repetem a mesma cor dominante nem o mesmo estilo dentro do mesmo gênero, para cobrir a roda de cores e vários gostos.

No mesmo gênero, duas skins nunca repetem a mesma combinação de tom de pele e tipo de cabelo. Todas as aparências são representadas com o mesmo cuidado, sem estereótipos, e seguem as proporções da seção 4.2. O catálogo, com a descrição de cada skin, fica em `.claude/artifacts/catalogo_skins.md`. As skins gratuitas são padrão: só roupa simples do dia a dia (camiseta, moletom ou jaqueta; bermuda, shorts, calça ou saia-short; meias e tênis), sem acessórios (óculos, fones, bonés, faixas, bijuterias, mochilas) e sem estampas além de um detalhe pequeno e simples. Acessórios, roupas especiais e outros extras ficam exclusivos das skins VIP, que serão implementadas no futuro (etapa 11).

### 3.1 Personagem, câmera e movimentação em tempo real

A câmera livre em terceira pessoa acompanha o avatar em perspectiva. Permitir girar ao redor dele, ajustar a inclinação e aproximar ou afastar a câmera. Preservar a visão do personagem junto a árvores, paredes e esquinas. Após girar ou alterar o zoom, o toque deve continuar levando ao ponto escolhido no chão.

No mapa, a distância da câmera varia de 3,4 a 7,4 unidades. A rodinha e a pinça continuam funcionando durante a rotação. Ao soltar um dos dedos da pinça, o outro pode continuar girando a câmera. O zoom tem limites moderados e aproxima o suficiente para ver o personagem de perto, sem atravessá-lo, e afasta só o bastante para ver o entorno próximo, sem virar visão aérea. A partir da distância inicial, a faixa de aproximar e a de afastar seguem a proporção 60/40. O zoom é rápido e fluido: a distância desliza suavemente até o valor pedido.

**Controles:** o jogo tem controles completos para celular (toque) e para PC (teclado e mouse), ativos ao mesmo tempo. O avatar só se move pelos direcionais (analógico na tela ou teclado); tocar ou clicar no chão não move o personagem.

- **Celular:**
  - **Direcional:** analógico no canto inferior esquerdo, só com a bolinha (sem base) e o ícone de direcional de controle, do mesmo tamanho e na mesma altura da bolinha de ação; para cima anda para frente, para baixo recua de costas, sem virar, e para os lados gira o personagem.
  - **Câmera:** segurar e arrastar em qualquer área livre da tela gira a câmera livremente; dois dedos abrindo aproximam e dois dedos fechando afastam.
  - **Ação dupla:** no canto inferior direito, uma bolinha só para pular e correr. Leva uma seta para cima. Tocar pula. Segurar alterna a corrida (liga ou desliga) com uma vibração leve. A corrida vem ligada por padrão, porque o público gosta de agilidade; desligada, o personagem anda devagar e desfila.
  - **Tamanho dos botões:** todos os botões redondos do HUD (direcional, ação, menu, emotes e suas opções) têm o mesmo tamanho, 45 px, a bolinha do menu reduzida em 25%.
  - **Card do personagem:** no canto superior esquerdo, um card de vidro com a face da skin em círculo (borda na cor do nível) e, ao lado, o apelido, o nível (número, nome e cor) e uma barra de XP alta com o XP escrito dentro ("0 XP"). Quando os limiares forem aprovados, o texto passa a mostrar quanto falta para o próximo nível.
  - **Buff de corrida:** logo abaixo do card, uma bolinha de vidro com o ícone de pessoa correndo, como um buff. Ela aparece com a corrida ligada e some com a corrida desligada. Os buffs ficam em ordem de ativação: o que ligou primeiro fica à esquerda e o mais recente entra à direita; trocar o emoji do humor não muda a posição dele, e um buff que desliga sai da fila e volta pelo fim quando ligar de novo. Enquanto os limiares de XP não forem aprovados (seção 5), toda conta mostra Nv. 1 · Iniciante com 0 XP.
  - **Humor:** a primeira opção dos emotes, junto do botão, abre uma janela só, sem abas e com rolagem, com os emojis mais usados e divertidos para mostrar o humor ou a situação no jogo. A lista é única e ordenada por afinidade, com os que combinam lado a lado: alegria e festa, descolado e comida, dúvida e ideia, sono, susto, tristeza e raiva, frio e calor, personagens, gestos (com tons de pele), destaque, jogo e vitória, escola e hobbies, e bichos no fim. Sem bandeiras, símbolos soltos, viagens ou objetos avulsos. Emojis com tons de pele mostram as variações ao segurar, como no teclado, e o tom escolhido vira o padrão da conta. O emoji escolhido é o humor atual do personagem, como um status. Sem VIP, o humor é um emoji só, e escolher outro troca. Com VIP ativo, o humor pode ter dois emojis: cada escolha entra no fim e, com dois já escolhidos, o mais antigo sai; escolher um que já está no humor não muda nada. Se o VIP acabar, fica só o mais recente. Os emojis do humor aparecem, cada um, como buff ao lado do buff de corrida e, lado a lado na ordem escolhida, acima do apelido, em cima do personagem, um pouco maior que o texto do apelido, com um espaço pequeno entre os dois, igual ao espaço entre o apelido e a cabeça. O apelido fica a uma distância fixa na tela acima da cabeça, a mesma em qualquer zoom da câmera. O X da própria tabela limpa o humor inteiro; tocar fora da tabela fecha sem mudar. O humor e o tom ficam guardados na conta e voltam ao entrar de novo. A lista é escolhida à mão em `lib/game/mood/configs/mood_emoji_config.dart`, sem pacote, só com emojis do Unicode 15.0 e adequados para 9 a 15 anos: nada de gestos ofensivos, carinha xingando, álcool, cigarro, remédios, sangue, armas, explosivos, morte, jogos de azar ou conotação sexual.
  - **Menu e emotes:** no canto superior direito, empilhados embaixo do minimapa: primeiro o botão de menu e, abaixo dele, o de emotes. Os dois abrem as opções para a esquerda, a primeira opção junto do botão. O menu traz escolher personagem, deixar os controles transparentes e, no stag, o painel de desempenho e os personagens de teste (seção do benchmark da etapa 13). Os emotes trazem acenar, dançar, não e sim. Tocar numa opção executa e fecha a lista.
  - **Minimapa:** no canto superior direito, um círculo de vidro com a área vista de cima (grama, caminho, lago, árvores e objetos) e uma seta amarela que mostra a posição e a direção do personagem, com o norte para cima.
  - **Transparência:** a opção do menu deixa os controles na tela transparentes, para ver melhor o mundo, sem desativá-los.
- **PC:**
  - **Movimento:** W anda para frente, S recua de costas, sem virar, A e D giram o personagem (as setas também funcionam); Shift liga e desliga a corrida, como segurar a bolinha de ação, e mostra ou esconde o buff de corrida.
  - **Ações:** Espaço pula; as teclas numéricas seguem a ordem da lista dos emotes: 1 abre o humor (emoji), 2 acenar, 3 dançar, 4 não, 5 sim, e novos emotes recebem as teclas seguintes.
  - **Câmera:** arrastar com o mouse (botão esquerdo ou direito) gira só a câmera; a rodinha ou a pinça do trackpad aproximam e afastam.
  - **Dicas:** o balão de cada botão na tela mostra a tecla equivalente.
- **Controles sincronizados:** teclado e toque passam por uma única ponte de entrada (`WorldInputService`), que o jogo lê. A tela reflete o teclado: com W, A, S, D ou as setas, o pino do direcional se move na mesma direção; Shift mostra ou esconde o buff de corrida na tela; Espaço e as teclas de emote mostram o botão correspondente pressionado enquanto a tecla está apertada. Toque e teclado juntos se somam, sem conflito.

A movimentação e a câmera seguem o estilo World of Warcraft, relativas ao personagem. Para frente anda para onde o personagem olha; para trás o personagem recua andando de costas, sem virar, olhando sempre para a frente, mais devagar que a caminhada (0,9 m/s) e nunca correndo, com a animação de andar tocada ao contrário; os lados giram o personagem, e a câmera gira junto. A câmera é só o ponto de vista, de cima e por trás, mirando à altura dos ombros e sem inércia: para de girar assim que o jogador solta o arrasto. girá-la, incliná-la ou aproximá-la nunca muda a direção nem o movimento do personagem; quem move e vira o personagem é o direcional ou o teclado. Enquanto o jogador segura e arrasta, a câmera fica onde ele a deixar (por exemplo, mostrando o rosto). Ao soltar com o personagem parado, ela continua onde foi deixada. Só quando o personagem anda, recua ou gira, ela volta suavemente (cerca de 0,4 s) à posição padrão, atrás do personagem e com a inclinação original, mantendo o zoom escolhido. Andar de lado (strafe) fica para quando houver animações laterais. Testar trajetórias curvas, diagonais e ângulos intermediários. Manter a velocidade independente da direção. No controle manual, o avatar pode assumir qualquer orientação.

Todas as skins usam o mesmo esqueleto humanoide, para que qualquer animação sirva em qualquer skin. Cabelo e roupa fazem parte da malha da skin e acompanham o movimento pelos pesos do esqueleto. Validar ombros, mangas, cotovelos, punhos, joelhos e pés de todos os ângulos, inclusive no zoom máximo. Evitar frestas e interseções entre corpo e roupa.

Iniciar correndo: a corrida vem ligada. Alternar caminhada e corrida segurando a bolinha de ação ou por Shift, que fazem a mesma coisa. Aplicar ambos os ritmos ao teclado e ao toque. Interpolar poses, preservar a fase da passada nas curvas e mudanças de ritmo e sincronizar os pés com a distância percorrida. Alternar braços e pernas em oposição e flexionar mais os cotovelos na corrida. Ao parar, preservar a última orientação e apoiar ambos os pés. A redução de movimento desativa a respiração no repouso e atenua movimentos da câmera.

O conjunto de animações é: repouso, andar, correr, pular, acenar, dançar, sim e não. O repouso é a animação do personagem parado. Pular funciona parado e em movimento, com impulso e aterrissagem. Os pés chegam a cerca de 80 cm do chão em todas as skins, para passar obstáculos de até uns 60 cm. A altura soma o clipe do Mixamo a uma parábola de gravidade, e a fase no ar do clipe é esticada para durar o mesmo que o voo (cerca de 0,6 s). Os valores de cada skin (pico dos pés no clipe e os momentos em que os pés saem e voltam ao chão) são medidos no GLB e registrados no enum da skin. Parado, agacha, pula só para cima e aterrissa com o clipe inteiro. Em movimento, sai direto do impulso, preserva o embalo e ganha 40% a mais de velocidade para frente (correndo vai bem mais longe que andando), inclina o corpo levemente para frente no ar, com pouco controle, e volta à passada ao tocar o chão. No chão, acelerar, desacelerar e parar são rápidos (cerca de 0,1 s), como no World of Warcraft: respondem na hora, sem deslizar e sem cortes secos. O embalo longo vale só no ar, durante o pulo. Os gestos locais são Acenar, Dançar, Sim e Não:

- **Acenar:** abrir a palma e articular o punho.
- **Sim e Não:** mover a cabeça vertical e lateralmente, respectivamente.

Durante o gesto, o avatar mantém a posição e a orientação atuais, sem virar para a câmera. Interromper o gesto ao andar. Com a redução de movimento ativa, usar uma pose estática temporária.

**Origem das animações:**

- O esqueleto e as animações vêm do Mixamo (Adobe, gratuito, de uso livre de royalties em jogos). Foi comparado no `boy_00` (base) com o esqueleto e os presets do Tripo, e o Mixamo deu o movimento mais natural.
- Para cada skin, o responsável envia ao Mixamo o ZIP gerado pelo script (`resources/mixamo/characters/<sexo>/<número>/upload.zip`, com OBJ, material e textura; o FBX exportado pelo Blender é recusado pelo Mixamo) e marca queixo, pulsos, cotovelos, joelhos e virilha, com o esqueleto padrão de 65 ossos.
- A skin de referência de cada sexo é a base (`boy_00` para os meninos e `girl_00` para as meninas; quando o conjunto padrão das meninas for definido, a `girl_00` baixa de novo os clipes que mudarem). Ela tem as oito animações baixadas do Mixamo, com a malha (FBX Binary, With Skin, 30 FPS, sem redução de keyframes; In Place em andar e correr), guardadas em `resources/mixamo/characters/<sexo>/<número>/<animacao>.fbx` com os nomes `idle`, `walk`, `run`, `jump`, `wave`, `dance`, `yes` e `no`.
- Só as skins de referência guardam as oito animações em `resources/mixamo/characters/`. Nas demais skins, o responsável baixa só o `idle` com a malha, que traz o esqueleto e os pesos daquele personagem. O script copia as outras sete animações da skin de referência do mesmo sexo: reproduz a orientação de cada osso e ajusta o deslocamento do quadril pela altura do personagem. No teste com o `boy_02`, a cópia ficou praticamente igual aos clipes baixados do Mixamo. Se um clipe copiado causar interseção de mãos, braços ou roupa num personagem, o responsável baixa só esse clipe no Mixamo para aquela skin, e o arquivo próprio passa a valer no lugar da cópia.
- As skins gratuitas usam os mesmos clipes do Mixamo, um conjunto para meninos e outro para meninas. O catálogo de skins (`.claude/artifacts/catalogo_skins.md`) lista, para cada animação e sexo, o termo de busca, a posição no resultado (linha e coluna, a partir do canto superior esquerdo) e o nome do clipe. Se os arquivos vierem com o nome do Mixamo (por exemplo `Breathing Idle.fbx`), o agente os renomeia para os nomes curtos.
- O script junta as animações num único GLB por skin, mantém andar, correr e pular no lugar e descarta transformações de objeto gravadas nas animações. Os demais clipes (repouso e gestos) conservam o deslocamento do quadril, para os pés ficarem plantados enquanto o corpo transfere o peso. Elas não são distribuídas como arquivos soltos.
- O esqueleto segue a hierarquia e os nomes do padrão Mixamo (`mixamorig:*`), igual em todas as skins.
- A velocidade de andar e correr é a mesma para todas as skins. Para os pés não deslizarem, o script mede a passada de cada skin (`--measure`), e o app ajusta o ritmo dos clipes de andar e correr à velocidade real a partir desse valor, registrado no enum da skin.
- Os clipes seguem os nomes curtos desta seção (`idle`, `walk`...), e não o prefixo `AN_` sugerido pela skill de animação.
- Uma animação que não ficar boa pode ser trocada por outra do Mixamo ou refeita por keyframes em script.

Novas animações entram no conjunto só com autorização.

## 4. Direção e produção artística

### 4.1 Referências visuais obrigatórias

Desde a etapa 01, avaliar a fidelidade do SkooLand às três referências em conjunto. Cada uma orienta aspectos específicos da experiência.

| Referência | O que aplicar no SkooLand | Como avaliar |
| --- | --- | --- |
| PK XD | Cores vivas, formas arredondadas, avatares expressivos, personalização e espaços sociais acolhedores | Distinguir o avatar, a roupa e os pontos de encontro à distância normal de jogo |
| Pokémon Violet | Exploração livre em terceira pessoa, natureza estilizada e sensação de espaço | Percorrer trilhas, girar a câmera e reconhecer caminhos entre árvores e áreas abertas |
| Pokémon Legends Z-A | Cidade cartoon detalhada, fachadas distintas, praças e movimento integrado ao ambiente | Reconhecer destinos pelas silhuetas dos prédios e acompanhar o avatar ao virar esquinas |

A pasta `.claude/artifacts/` reúne as referências do projeto, geralmente imagens ou dicas. Consultá-las junto com a tabela acima ao criar ou avaliar personagens, cenários e interface.

| Arquivo | O que orienta |
| --- | --- |
| `.claude/artifacts/turnaround_menino.png` e `.claude/artifacts/turnaround_menina.png` | Estilo e proporções dos personagens: frente, perfil e costas na mesma escala, acabamento do rosto, cabelo e roupa. Geradas pelo responsável a partir de prompt; análise em `.claude/artifacts/analise_referencia_corpos_base.md` |
| `.claude/artifacts/characters/<sexo>/<número>.png` | Imagem de referência de cada skin, usada para gerar o modelo no Tripo e para comparar o resultado final |
| `.claude/artifacts/characters/<sexo>/<número>_face.png` | Face quadrada de cada skin, fornecida pelo responsável e copiada para `assets/characters/<sexo>/<número>_face.png`, que a tela Escolha seu personagem usa |

Criar personagens, mapas, edifícios, símbolos e interface originais do SkooLand. Usar as referências para orientar proporções, cores, iluminação e movimento. Preservar a identidade própria do jogo e os direitos de terceiros.

**Marca.** O nome é SkooLand, sempre escrito assim (S e L maiúsculos, junto). A abreviação oficial é **SKL**, usada no ícone do app e onde o nome inteiro não couber. A logo leva o nome inteiro; o ícone do app é simples, só com as letras SKL no centro. Logo, ícone e backgrounds são gerados pelo responsável a partir dos prompts-base abaixo (em inglês, que os geradores entendem melhor), trocando só o trecho entre colchetes. Os arquivos aprovados entram em `assets/` e as referências ficam em `.claude/artifacts/`. Nenhuma arte pode copiar logos, personagens ou cenários de outros jogos.

- **Prompt-base da logo:**
  > Original game logo for "SkooLand", a cheerful educational 3D multiplayer game for kids aged 9 to 15 set in a Brazilian tropical city. The word "SkooLand" in a chunky, rounded, friendly display typeface, slightly bouncy baseline, sunshine yellow letters (#FFC21A) with a thick deep navy outline (#1B2A4E), a soft lagoon teal (#00847A) inner shadow and a glossy satin highlight on the top half of each letter. Small playful details integrated into the letters: a jacaranda purple flower on the "S", a tiny observatory dome or star over the "L", a leaf from a tropical palm. Stylized 3D cartoon render, soft studio lighting, vibrant saturated colors, clean silhouette readable at small sizes. Centered, isolated on a transparent background, no extra text, no mascot, no watermark. [variação: horizontal / empilhada]
- **Prompt-base do ícone do app:**
  > Minimal original mobile app icon for the game "SkooLand". Only the three letters "SKL" centered, in a chunky rounded bold typeface, sunshine yellow (#FFC21A) with a thick deep navy outline (#1B2A4E) and a subtle glossy satin highlight. Plain lagoon teal (#00847A) background with a very soft radial light in the center, no other elements, no scenery, no characters, no small details. Flat front view, perfectly centered, generous margin so it survives the rounded-square and circle masks of iOS and Android, 1024x1024, crisp edges, no text besides SKL, no watermark.
- **Prompt-base dos backgrounds brasileiros:**
  > Original stylized 3D cartoon background for a kids' educational game called SkooLand, set in a sunny Brazilian tropical city. Scene: [lugar, por exemplo: interior de um observatório com janelas para a baía / praça com calçadão de ondas em preto e branco / feira com barracas coloridas / escola com pátio e mangueiras]. Brazilian elements chosen to fit the scene: jacaranda and ipê trees in bloom, palm trees, granite mountains by the sea, colonial facades with colorful window frames, terracotta roofs, wave-pattern sidewalks, tropical plants. Bright saturated colors, rounded friendly shapes, soft warm sunlight with gentle shadows, light haze in the distance, rich but uncluttered detail. [área livre: deixe o centro ou o lado indicado vazio e plano para a interface ou o personagem]. Wide 16:9, 1664x936, no people, no characters, no text, no logos, no real brand names, no watermark.

### 4.2 Acabamento e validação

Adotar cartoon 3D em tempo real, cores vivas e harmoniosas, silhuetas claras e volumes arredondados. Usar toon shading com faixas de luz e sombra legíveis, iluminação suave e sombras de contato. Destacar o avatar e as interações pelo contraste com o ambiente. Manter a interface simples, legível e sem excesso de estímulos. Os personagens são pré-adolescentes estilizados, sempre com aparência de 12 anos, no acabamento de animação 3D das folhas de referência. Têm cerca de 5 a 6 cabeças de altura, rosto expressivo com olhos grandes, sobrancelhas marcadas, nariz e boca delicados, pescoço visível, membros longos e roupas atuais da faixa de 9 a 15 anos. Evitar proporções chibi e elementos de primeira infância. Cada personagem é uma skin completa e predefinida (seção 3). As skins preservam a textura pintada do modelo, com sombreamento suave e sem faixas duras. O contorno fino é opcional e é decidido na validação da etapa 03. O toon shading em faixas continua valendo para o cenário.

Criar no Blender cenários estilizados e preparar as skins para o jogo. Manter as fontes editáveis, a escala comum e o pivô dos pés no chão. Exportar malhas, materiais, esqueleto e animações para renderização em tempo real. Separar as pastas:

- Tudo que é de personagem se organiza por sexo e número: pasta `boy` ou `girl`, e dentro dela um arquivo ou pasta por personagem, em ordem (`00` para a base, depois `01`, `02`, `03`...). O ID da skin continua `<sexo>_<número>` (por exemplo `boy_01`), usado no código, na rede e nos comandos do script; os arquivos ficam em `<sexo>/<número>`.
- `assets/` guarda só os arquivos prontos usados pelo app. As skins finais ficam em `assets/characters/<sexo>/<número>.glb`, um arquivo por skin.
- `resources/` guarda os arquivos de projeto, primeiro por ferramenta e depois por tipo (`resources/<ferramenta>/characters/<sexo>/...`): fontes do Blender em `resources/blender/characters/<sexo>/<número>.blend`, modelos brutos do Tripo em `resources/tripo/characters/<sexo>/<número>.fbx`, e o ZIP de envio ao Mixamo (`upload.zip`) e as animações baixadas de lá em `resources/mixamo/characters/<sexo>/<número>/`. A pasta `resources/` inteira fica fora do git por causa do tamanho; guardar uma cópia de segurança dela fora do repositório.

As skins são geradas pelo Tripo a partir de uma imagem, neste fluxo:

1. O agente escreve o prompt da imagem de referência da skin a partir do prompt-base de `.claude/artifacts/catalogo_skins.md`, trocando só aparência e roupa. O responsável anexa ao gerador a imagem da base `boy_00` ou `girl_00` como referência de estilo, para todas as skins manterem o mesmo visual.
2. O responsável gera a imagem da frente, com um personagem só, e a guarda em `.claude/artifacts/characters/<sexo>/<número>.png`.
3. O agente gera o modelo no Tripo pelo MCP `tripo` (escopo de usuário, `https://msapi.tripo3d.ai/mcp`, conta do responsável), a partir dessa imagem, sempre com as mesmas configurações:
   - modo imagem para 3D, modelo P2.0, uma geração por pedido;
   - malha Smart (para jogos), topologia quad nova, 5.000 polígonos (padrão);
   - completar com IA ativado;
   - textura ativada, qualidade 2K, com iluminação;
   - PBR ativado.

   O resultado é exportado do Tripo em FBX (com textura embutida, preset Blender) e guardado bruto em `resources/tripo/characters/<sexo>/<número>.fbx`. O FBX é o formato de entrada porque o Mixamo só aceita FBX e o Blender não lê o GLB comprimido (meshopt) do Tripo. Cada geração consome créditos da conta do responsável: gerar de novo só quando o resultado não servir, e informar o motivo.
4. O agente gera o ZIP para o Mixamo (`build_skin.py -- --mixamo-upload <skin_id>`). O responsável faz o esqueleto no Mixamo e baixa o `idle` com a malha; o script completa as outras animações a partir da skin de referência, conforme a seção 3.1.
5. O agente monta a skin final com o script versionado `scripts/art/build_skin.py -- --animated <skin_id>`, executado com `blender --background`. O script gera `assets/characters/<sexo>/<número>.glb` e a fonte `resources/blender/characters/<sexo>/<número>.blend`. A face da skin é fornecida pelo responsável em `.claude/artifacts/characters/<sexo>/<número>_face.png` e copiada para `assets/characters/<sexo>/<número>_face.png`.

Todo o processamento é gratuito e feito no Blender:

- Manter um único personagem. A malha Smart do Tripo já vem leve, em quads e com textura, e é usada como está. Só um modelo antigo ou pesado (acima de 40 mil triângulos ou fragmentado) tem a malha refeita, com até 40 mil triângulos preservando silhueta, rosto e mãos, e a cor transferida (bake) para uma textura de 2048 px.
- Ajustar a escala, com o pivô nos pés no chão e a frente voltada para a câmera do app.
- Usar o esqueleto e os pesos do Mixamo, com no máximo 4 ossos por vértice.
- Aplicar as animações comuns.
- Enquanto as animações de uma skin não chegam, o script pode gerar uma prévia sem animação, com esqueleto e pesos próprios (`build_skin.py -- <skin_id>`). Ela é substituída pela versão animada.
- Exportar para o app em GLB (arquivo único e binário, o formato mais leve e direto para o three_js), com malha, esqueleto, textura embutida em JPEG e animações.

Nomes: malha `SM_Skin_<skin_id>`, armadura `ARM_Skin`, coleção `COL_Skin_<skin_id>` e material `skin`. Versões mais leves para muitos jogadores na tela (LOD e impostores, seção 7.2) serão definidas na etapa de multiplayer.

Antes da distribuição, confirmar que o plano do Tripo usado permite uso comercial dos modelos e registrar no catálogo de assets a origem, o plano e a licença de cada skin. Os arquivos e scripts dos antigos corpos-base customizáveis saem do projeto.

**Blender e serviços externos:**

- O Blender pode ser usado pelo MCP `blender-mcp`, registrado em `.mcp.json` na raiz, para revisar e ajustar com o Blender aberto e o add-on conectado (porta 9876). Os resultados finais continuam saindo dos scripts versionados em `scripts/art/`, para serem gerados de novo pela linha de comando.
- A Poly Haven (CC0, gratuita) fica ativa no add-on para texturas, HDRIs e modelos de apoio. Registrar no catálogo de assets todo recurso dela que entrar no app.
- A partir das etapas de mundo e objetos, os geradores do plano Premium do MCP for Blender (Hunyuan3D, Tripo, Hyper3D Rodin, Meshy) podem gerar cenário e objetos. Isso só vale depois que o responsável assinar o plano e que a licença de uso comercial dos modelos gerados estiver confirmada e registrada. Até lá, e para qualquer outro uso, essas integrações ficam desligadas.
- Cada modelo gerado passa por limpeza de malha, orçamento de triângulos e ajuste ao visual antes de entrar no jogo. É registrado no catálogo de assets com a origem e a licença.
- Sketchfab e outros serviços pagos de assets continuam proibidos.

A validação visual é sempre manual, feita pelo usuário. Reservar ilustrações 2D para a interface e materiais de apoio.

Desde a primeira cena, comparar a área jogável com as referências em repouso e em movimento. Registrar os aspectos avaliados, as diferenças percebidas e os ajustes solicitados. Antes de ampliar o mundo ou produzir o catálogo em escala, obter aprovação manual de uma pequena área jogável com acabamento próximo ao final. Conferir as transições entre repouso, caminhada e corrida, a câmera e a leitura das rotas. A meta é 60 FPS em dispositivos compatíveis, medidos conforme a seção 8.

Registrar no catálogo a origem, autoria, licença, versão, caminho da fonte e do arquivo exportado e situação de aprovação de cada recurso. Verificar direitos de uso comercial antes da distribuição. Não contratar ferramentas pagas antes de validar a necessidade.

## 5. Sistemas de aprendizado e progressão

Motor de desafios orientado a dados: id, instituto, dificuldade, versão, instruções, modalidade, tipo de mecânica, configuração, critérios de conclusão e recompensa. Conteúdo novo compatível com mecânicas existentes pode ser publicado via Supabase sem nova versão do app; mecânicas novas exigem código. Validar esquema e versionar conteúdo. Começar com associação, escolha, sequência e atividades colaborativas simples (propostas). Evitar depender de IA generativa em tempo real no MVP.

XP por conclusão; níveis Iniciante (verde, Nv.1), Intermediário (azul, Nv.2), Avançado (roxo, Nv.3), badges cristalinos e apelido. Progressão geral e por instituto é proposta pendente; limiares e valores de XP serão aprovados antes de implementar. Não depender só da cor para comunicar nível.

Duelos de conhecimento na praça com convite, perguntas, respostas, resultado e recompensa validados no backend. Perder um duelo preserva o XP de aprendizado. Não há transferência de XP entre jogadores. Pontos competitivos separados continuam em avaliação. Definir recompensas, limites, empate, abandono e prevenção de conluio antes da implementação. Sem apostas ou dinheiro real.

## 6. Comunidade e áudio

Somente chat global moderado. Não há DM, chat privado, chat de dupla, voz ou vídeo. Canais técnicos de atividades não são canais de conversa. Mural público na praça com cartões, apelido, conquistas e frases positivas. Expressões emocionais opcionais, sem exposição sensível; proposta de usar mensagens predefinidas inicialmente. Moderar antes da distribuição, impedir dados de contato, assédio, discriminação e conteúdo impróprio; denúncias, bloqueio/mute, limites de frequência e revisão humana. Não depender exclusivamente de filtro de palavras.

### 6.1 Identidade sonora de SkooLand

A sonorização deve tornar SkooLand um lugar cativante e aconchegante, que dê vontade de explorar e ao qual seja gostoso voltar. Música, sons do ambiente e efeitos das ações devem trabalhar juntos para criar uma experiência imersiva. O clima muda com a atividade, mantendo uma identidade musical reconhecível em toda a cidade.

- **Exploração e descanso.** Usar melodias alegres e leves ao explorar e arranjos mais calmos nos espaços de descanso. Deixar pausas para ouvir o ambiente. Na praça, por exemplo, a água do lago ganha presença à medida que a criança se aproxima e se mistura ao som das folhas e dos pássaros.
- **Movimento e interação.** Sincronizar os passos com o contato dos pés no chão. Variar o ritmo entre caminhada e corrida e o timbre conforme a superfície. Tocar um botão, trocar uma peça de roupa ou concluir um gesto deve produzir uma resposta curta, agradável e satisfatória.
- **Aprendizado e conquistas.** Dar a cada instituto uma sonoridade própria. Durante os desafios, manter a música discreta para favorecer a concentração. Celebrar descobertas e conquistas com pequenas frases musicais. Quando a criança errar, usar um sinal gentil que convide a tentar novamente.
- **Conforto e imersão.** Fazer transições suaves entre áreas, equilibrar os volumes e variar efeitos frequentes. Evitar picos bruscos, repetições cansativas e excesso de sons simultâneos, especialmente quando vários jogadores estiverem próximos.

Manter a biblioteca de músicas pré-geradas por IA com direitos verificados, sem geração musical em tempo real ou promessas clínicas de bem-estar. Oferecer controles independentes de música e efeitos. Toda informação importante transmitida por som também deve ser perceptível com o áudio desligado.

**Validação de escuta.** Na etapa 31, percorrer a praça andando e correndo, aproximar-se e afastar-se do lago, entrar em um instituto e jogar um desafio com erro, nova tentativa e conquista. Verificar se os sons identificam os lugares, acompanham as ações e continuam agradáveis após várias repetições. Conferir as transições, a clareza dos efeitos em espaços movimentados e a compreensão da atividade com o áudio desligado.

## 7. Arquitetura

Flutter mantém a interface, navegação, acessibilidade, entrada e ciclo de vida. O pacote three_js renderiza o mundo, a câmera e o personagem 3D. A lógica de movimento fica em Dart. Flame pode apoiar componentes auxiliares do jogo. Supabase: Auth, PostgreSQL, Realtime, Storage, RLS, RPC e Edge Functions quando necessário. Sem servidor WebSocket próprio, Redis, RabbitMQ, FastAPI ou microsserviços. Ferramentas locais de arte não integram infraestrutura de produção.

Estrutura obrigatória do projeto. Dentro de cada módulo de `lib/core/`, `lib/game/` e `lib/features/`, organizar os arquivos pelas pastas e convenções de nomes da development (`.claude/DEVELOPMENT.md`), acrescidas de `configs` (configurações estáticas) e `failures` (exceções). `lib/core/` cumpre o papel de `commons` da development, inclusive o design system em `lib/core/theme/`. O que esta estrutura não cobrir segue a development.

    lib/app/                  # inicialização, carregamento inicial e navegação
    lib/core/                 # contratos e serviços compartilhados (env, injection, log, notifier, preload, theme)
    lib/game/world/           # mapa, câmera, colisões
    lib/game/character/       # rig, attachments, animações, compositor
    lib/game/multiplayer/     # conexão e sincronização
    lib/features/             # auth, skin_select, institutes, challenges,
                              # progression, duels, chat, mural, music, settings
    assets/                   # arquivos prontos usados pelo app (characters/boy|girl/NN.glb, fontes, áudio)
    resources/                # arquivos de projeto por ferramenta: blender/, tripo/, mixamo/ (fora do pacote)
    supabase/migrations/      # schema, RLS, RPC
    supabase/functions/       # operações privilegiadas
    scripts/art/              # exportação local
    test/                     # testes unitários e widgets
    integration_test/         # jornadas

A pasta `.claude/` guarda o conhecimento do projeto fora do código:

    .claude/CLAUDE.md         # regras gerais e hierarquia
    .claude/BUSINESS.md       # este documento, dono da verdade
    .claude/DEVELOPMENT.md    # boas práticas genéricas, editado somente pelo responsável
    .claude/artifacts/        # referências, relatórios de validação, histórico de entregas
                              # e catálogo de assets
    .claude/skills/           # skills de ferramentas (Blender, three.js etc.), abaixo da business

O pacote `flutter_angle` (o renderizador do three_js) fica declarado diretamente: ao liberar uma tela 3D, ele zera a biblioteca EGL compartilhada por todas as telas, e o jogo a recarrega em seguida (`RenderViewerService`) para a outra tela 3D aberta continuar funcionando. O pacote usado é uma cópia corrigida do `flutter_angle` 0.4.3 em `third_party/flutter_angle/` (apontada por `dependency_overrides`), só com Android, iOS e macOS. A correção: o ANGLE do pacote só existe para Android de 64 bits (`arm64-v8a`), e o original tentava usá-lo também em aparelhos de 32 bits, como o Galaxy J7 Neo, que fechavam ao abrir o 3D; a cópia só usa o ANGLE quando as bibliotecas dele carregam e, se não carregam, usa o OpenGL ES do próprio aparelho. Ao atualizar o `flutter_angle`, conferir se a versão nova já corrige isso antes de trocar a cópia; se não corrigir, reaplicar a correção. A interface usa o pacote `material_ui`, substituto do `package:flutter/material.dart` descontinuado no Flutter 3.50, personalizado pelo tema do SkooLand em `lib/core/theme/`. A tipografia é a Nunito, fonte variável embutida em `assets/fonts/` com licença OFL, sem download em tempo de execução. Os pesos são definidos no tema pelo eixo `wght`. A paleta é única para a interface e para a cena 3D: os tons-base ficam em `lib/core/theme/configs/theme_palette_config.dart`, e as cores da interface e do mundo derivam deles. A cena só define à parte os tons próprios do cenário, como troncos, folhagens, pedras e pele. O pacote `three_js_core_loaders` (carregadores do three_js) também tem uma cópia corrigida em `third_party/three_js_core_loaders`, declarada em `dependency_overrides`: a decodificação das texturas embutidas nos GLB (JPEG/PNG em Dart puro, pacote `image`) roda num isolate (`Isolate.run`), para não travar a interface durante o carregamento. Ao atualizar o three_js, reaplicar essa correção ou remover a cópia se a versão nova já decodificar fora da thread principal.

As artes locais de `assets/backgrounds/` se alternam entre carregamentos. O acesso e as telas de conta usam o exterior do observatório e a escolha de personagem usa o interior. A interface acompanha a cidade com uma linguagem comum a meninos e meninas. O visual é alegre, com cores vivas e saturadas tiradas da natureza real (grama, água, troncos, ipês) e muito branco, para a faixa de 12 anos, sem ser exageradamente infantil, com botões com volume e painéis de vidro. Os ícones são do Lucide, no traço padrão, sem pacote: a fonte oficial (`lucide-static` 1.94.0) fica em `assets/fonts/Lucide.ttf`, com a licença ao lado, e cada ícone usado é declarado em `ThemeIconsConfig` com o código do `codepoints.json` da mesma versão. Para um ícone novo, adicionar a constante; para atualizar o Lucide, trocar a fonte e conferir os códigos. Não usar os ícones do Material. O design completo (direção, cores, tipografia, geometria, componentes, telas, estados, fluxos, roteiro de implementação e aceite) está em `.claude/DESIGN.md`; os valores ficam no código, em `lib/core/theme/`. Todas as telas usam os componentes do tema, para que o estilo seja um só.

O three_js e outras APIs externas que exigem tipos nullable são a única exceção à regra de evitar null da development. Isolar esse uso nos services que adaptam essas APIs e expor somente tipos não nulos ao restante do código.

Modelo de dados proposto: profiles (conta, que é o personagem: sexo e apelido definidos na criação, apelido único, skin atual, situação VIP e data da última troca de apelido), private_accounts (dados restritos), guardian_consents, skins (catálogo, grátis ou VIP), player_skins (skins liberadas por jogador), institutes, challenge_definitions, challenge_sessions, challenge_participants, xp_ledger, progression, duels, chat_messages, mural_posts, reports, moderation_actions. Separar dados públicos e privados. Versionar migrations e catálogo. Usar transações e chaves de idempotência para XP; nunca aceitar resultado ou recompensa arbitrária do cliente. RLS com testes de acesso indevido, credenciais privilegiadas somente no backend. Dados pessoais e consentimento conforme revisão legal.

### 7.1 Multiplayer

Supabase Realtime via WebSocket persistente, canais lógicos por região/instância e atividade. Broadcast para movimento efêmero, Presence para entrada/saída e presença, banco para estado durável. Não gravar cada posição no PostgreSQL. Mensagens de movimento com sequência, posição, direção e animação; validar limites, descartar eventos antigos, interpolar remotos. Cliente local não espera rede. Aparência sincronizada pelo ID da skin, não por imagens. Realtime não é servidor autoritativo de movimento; aceitar essa limitação para mundo social, nunca para XP ou resultados. Usar canais autorizados, evitar confiar em identidade declarada pelo payload.

Proposta inicial: 5–10 atualizações/s por jogador ativo, envio por mudança, reduzir em repouso; medir fanout (N × (N−1) × frequência), limites e custo real do plano. Testar 2, 10, 20 e 30 jogadores progressivamente, sem prometer capacidade antes de medir. Dividir regiões/instâncias se necessário. Chat global é único canal social; moderar no backend antes de publicar. Reconectar, ressincronizar estado, limpar subscriptions e evitar duplicação. Atividades em dupla têm sessão autorizada e estado validado.

### 7.2 Escala online e otimização

Meta de produto: suportar milhares de jogadores online ao mesmo tempo (referência de planejamento: 1000) sem que nenhum aparelho sinta diferença, porque cada um só recebe e desenha uma parte pequena do mundo. A capacidade real é medida, nunca prometida antes (seção 7.1). Técnicas obrigatórias, aplicadas nas etapas de multiplayer (20 a 22) e revisadas a cada etapa que mexer em rede ou render:

- **Instâncias (shards):** cada mapa ou fase (clareira, praça, cada instituto) existe em várias cópias com capacidade máxima. Quando uma enche, o servidor abre outra igual ("Praça 1", "Praça 2"...). A capacidade inicial sai do benchmark da etapa 13 (o número de personagens que o aparelho mínimo aguenta na meta, com folga), com proposta provisória de 30 por instância até medir. Ao entrar, o jogador vai para a instância com amigos ou dupla ativa; se não houver, para a mais cheia que ainda tem vaga, para o mundo não parecer vazio. Instâncias vazias fecham sozinhas.
- **Área de interesse (AOI):** dentro da instância, o mundo é dividido numa grade espacial; cada jogador recebe só os eventos das células vizinhas à sua, com histerese na borda para não ficar entrando e saindo. Quem está fora da área aparece só no minimapa, como ponto, com atualização lenta.
- **Orçamento de render por aparelho:** limite fixo de personagens completos na tela (os mais próximos e os da dupla têm prioridade); os demais caem nos níveis seguintes. Níveis de detalhe: perto, modelo completo animado; médio, modelo simplificado (LOD) com animação em taxa menor; longe, impostor (imagem plana virada para a câmera, instanciada) ou nada. Fora da câmera, sem skinning nem mixer (só a posição avança). Apelido e humor só nos personagens próximos. Os números do orçamento vêm do benchmark da etapa 13 e ficam no código como configuração por perfil de aparelho (entrada, intermediário, topo), escolhido pelo FPS medido nos primeiros segundos e ajustado sozinho se o FPS cair.
- **Assets dos jogadores remotos:** cópias dos modelos já carregados (texturas e geometria compartilhadas), texturas comprimidas (KTX2) e menores para remotos, material único por skin, sem nada carregado da rede durante o jogo além do ID da skin.
- **Rede eficiente:** envio só quando muda e com taxa adaptativa (mais alta perto e em movimento, baixa parado ou longe); mensagens binárias pequenas com posição quantizada (centímetros em inteiros curtos), direção em um byte, animação e humor por índice; compressão por diferença (só o que mudou desde o último estado confirmado); várias mudanças agrupadas numa mensagem por tick; prioridade por distância quando o orçamento de banda apertar.
- **Suavidade dos remotos:** interpolação de snapshots com um pequeno atraso de buffer (cerca de 100 ms), extrapolação curta (dead reckoning) quando um pacote atrasa e correção suave, sem teleporte, quando o erro é pequeno. O jogador local nunca espera a rede (predição local).
- **Servidor:** valida limites (velocidade máxima, área do mapa, taxa de mensagens) e descarta o que for impossível ou antigo; XP, desafios, duelos e economia são sempre decididos no servidor. Se as medições da etapa 22 mostrarem que o Supabase Realtime não sustenta o fanout das instâncias no custo aceitável, o movimento passa para um servidor de jogo dedicado (decisão do responsável, seção 12), mantendo o Supabase para conta, chat, mural e estado durável.
- **Resiliência:** heartbeat, reconexão com espera crescente e aleatória, ressincronização completa do estado ao voltar, e degradação gradual sob carga (reduz taxa e AOI antes de cair).
- **Medição contínua:** testes de carga com clientes robôs sem tela (headless) simulando de 10 a 1000 jogadores distribuídos em instâncias, medindo banda por jogador, latência, fanout, CPU e custo; métricas de produção por instância (jogadores, mensagens por segundo, FPS médio informado pelos clientes).

## 8. Qualidade e segurança

Ao abrir o app, o splash nativo (`assets/backgrounds/bg_splash.png` sobre preto, gerado pelo `flutter_native_splash`) é o único splash: o `main.dart` segura ele com `FlutterNativeSplash.preserve` durante a inicialização do app (orientação e injeções) e até as artes de fundo do carregamento estarem prontas; aí a tela de carregamento é desenhada e o `AppBootScreen` libera o splash com `FlutterNativeSplash.remove`, sem splash desenhado pelo Flutter e sem salto visual entre telas. Depois vem o único preload com tela do jogo: o carregamento inicial, uma vez por abertura do app, que lê os arquivos e monta os modelos 3D de todas as skins dos dois sexos, com esqueleto, animações e texturas, além dos retratos, das artes de fundo e, depois, sons e demais recursos globais; ao terminar, abre o login. Depois dele as telas abrem prontas, sem tela de carregamento: o que for pesado carrega antes, escondido, enquanto o botão que levou até lá mostra o spinner. No login, o botão Entrar (e o Confirmar do código) gira enquanto a Escolha seu personagem monta a prévia 3D por trás; ela aparece quando a prévia está pronta. Na Escolha seu personagem, o botão Entrar gira enquanto o mapa monta o cenário, o avatar e as animações, pré-compila os shaders e desenha os primeiros quadros; o mapa aparece já pronto. A montagem pesada é feita em etapas que liberam quadros entre si, para o spinner e a tela não travarem. As demais trocas de tela (documentos, VIP, troca de apelido, voltar ao login, sair do mapa para a seleção) não têm carregamento: abrem com uma transição curta, e a seleção volta com a prévia que já estava montada. A troca de abas, campos ou estados de um mesmo formulário mantém a tela. Ao sair do mapa, os 10 segundos de contagem precedem a volta à seleção. A tela Escolha seu personagem e o mapa usam cópias dos modelos já montados, que compartilham as texturas, sem montar de novo. A montagem do mapa acontece a cada entrada num mapa ou fase (clareira, praça, institutos). No carregamento inicial a barra fica cheia desde o início. Um brilho atravessa a barra até a conclusão real, quando a tela desaparece suavemente. O leitor de tela informa o passo e a porcentagem reais. Com movimento reduzido, a barra fica estática e a saída é imediata. Enquanto carrega, mostra frases curtas que se alternam (por enquanto "Que bom que você chegou! Estávamos te esperando..." e "Aqui você aprende enquanto joga.", fixas no app; depois as frases passam a vir do banco de dados para variar). A versão do jogo, lida da compilação (pacote `package_info_plus`), aparece no rodapé dos formulários do login. Meta 60 FPS em dispositivos compatíveis, frame budget aproximado 16,67 ms; medir em profile/release em aparelhos reais, inclusive de entrada. Cache, atlas, culling, carregamento antecipado, pooling apenas quando necessário, evitar alocações e I/O no update/render, limitar animações fora da câmera. Medir frame times, memória, consumo de rede e estabilidade em sessões prolongadas. No ambiente stag, um painel de desempenho mostra FPS, tempo de quadro (médio, 95% e pior), chamadas de desenho, triângulos, geometrias e texturas. Meta de chamadas de desenho abaixo de 100 por quadro. Testar perda de conexão e retorno do background. O jogo é só horizontal, sem modo vertical: o manifesto do Android (`sensorLandscape`) e o Info.plist do iOS (só paisagem, em tela cheia no iPad) travam a paisagem desde a abertura, e o app reforça a orientação em `initialize()`. Com o aparelho em pé, o jogo já abre deitado e gira sozinho entre as duas paisagens. Aparelho mínimo: iPhone 6s (iOS 15, 667×375 pontos na horizontal) e, no Android, celulares de entrada com tela de 640×360 dp (como o Galaxy J7 Neo). Toda tela precisa caber em 640×360 sem overflow, rolando quando o conteúdo não couber. O layout é mobile first e proporcional: desenhado na base do iPhone 6s e escalado pela altura da tela, crescendo um pouco nos celulares maiores e se adaptando com mais espaço em tablets e desktop (regra completa no DESIGN.md, seção 05). As telas são otimizadas para 16:9. No macOS, a janela abre em 1280×720 e mantém a proporção 16:9 ao redimensionar, com mínimo de 960×540. Interface com áreas de toque amplas, texto legível, contraste, instruções simples, feedback imediato, redução de movimento, controles de áudio e alternativas a sinais apenas sonoros ou cromáticos. Usar semântica Flutter nas interfaces e alternativas acessíveis para interações do mundo.

Proteção infantil desde a fundação: LGPD, ECA e demais normas aplicáveis; revisão jurídica antes do lançamento. Melhor interesse da criança, minimização de dados, participação dos responsáveis e consentimento quando exigido, faixas etárias adequadas, exclusão e retenção limitada, controle de acesso, moderação e resposta a incidentes. Sem publicidade comportamental ou coleta desnecessária. Testes sociais iniciais somente com contas de teste/adultos autorizados; não liberar para crianças antes de validar proteções. Sem exposição pública de idade, localização ou contatos. Não registrar conteúdo sensível desnecessariamente em logs.

## 9. Protocolo obrigatório de desenvolvimento

Cada etapa tem escopo pequeno, entrega executável e validação manual. Estados: PENDING, IN_PROGRESS, AWAITING_VALIDATION, CHANGES_REQUESTED, BLOCKED, APPROVED. A tabela do roadmap está na ordem de execução, e o número de cada etapa é o identificador fixo dela (não muda quando a ordem muda). As etapas que dependem de créditos ficam por último, antes só dos builds e do beta (etapa 35), que precisam do jogo completo. BLOCKED marca uma etapa parada por dependência externa (por exemplo, créditos), com o motivo entre parênteses. Tudo que precisa gerar modelos 3D ou gastar créditos de serviços pagos (Tripo, geração de imagem ou vídeo, geradores do Blender, renders na nuvem) fica para depois como BLOCKED (aguardando créditos): a etapa segue com o que já existe e é aprovada sem essa parte, e a parte que falta vai para a lista "Pendências que aguardam créditos" abaixo; uma etapa que depende inteiramente disso fica BLOCKED na tabela. Nada é gerado nem gasto sem o responsável confirmar que os créditos voltaram. Somente o usuário autoriza APPROVED após rodar e testar. Agente implementa apenas etapa atual, executa format/analyze/test e testes pertinentes, informa comandos para rodar, alterações, limitações, decisões e roteiro manual. Não alegar execução que não ocorreu. Registrar feedback, corrigir e repetir; não avançar automaticamente. Mudanças em etapas aprovadas exigem autorização. Sem dependências ou expansão de escopo sem aprovação. Seguir obrigatoriamente as skills de `.claude/skills/` aplicáveis a cada tarefa (Blender, three.js e demais): carregá-las antes de começar, aplicar suas orientações e checklists e informar na entrega quais foram usadas. Quando uma skill contrariar a business, vale a business e o conflito é informado ao usuário.

## 10. Roadmap executável

Esta seção é a única fonte oficial do roadmap. Consultar e atualizar a tabela abaixo para acompanhar as entregas, os critérios de validação e o estado de cada etapa. Começar pela etapa 01. Todas as etapas começam em `PENDING` e cada avanço exige aprovação explícita do usuário, conforme a seção 9.

Desde a etapa 01, seguir a seção 3.1 para câmera e movimentação, a seção 4 para direção artística e referências visuais obrigatórias e a seção 8 para qualidade, segurança, acessibilidade e desempenho.

Guardar os artefatos, como relatórios de validação, histórico de entregas e catálogo de assets, na pasta `.claude/artifacts/`. Identificar a etapa correspondente em cada registro de validação. Manter as regras e o andamento do projeto neste documento.

Plataforma de testes: durante o desenvolvimento, executar e validar somente no macOS (`fvm flutter run -d macos --dart-define-from-file=envs/stag.json`). As medições de desempenho e os testes multiplayer das etapas anteriores à 35 usam o macOS como referência, inclusive com duas instâncias do app. Os builds Android e iOS ficam para a preparação de produção, na etapa 35, quando as medições em aparelhos reais da seção 8 passam a valer.

### Primeiro marco — demonstração local de SkooLand

Priorizar uma partida curta e completa antes da infraestrutura online. Começar pela etapa 01 e antecipar apenas o necessário das etapas abaixo. A numeração da tabela permanece como referência para o MVP completo.

1. Validar o personagem 3D com uma skin, repouso, caminhada, corrida, pulo, gestos e movimento em 360°. Conferir a deformação em movimento antes de produzir o catálogo de skins (02 a 13).
2. Explorar uma praça pequena com água e vegetação animadas e entrar no Instituto de Matemática (14 a 17 e 23 a 24).
3. Resolver um desafio solo, poder tentar novamente, receber uma recompensa visual e voltar à praça ou repetir a atividade (25 e 27). A recompensa local não gera XP na conta nem restringe a escolha de skin.

Validar se o jogador encontra o instituto, entende a atividade e consegue concluí-la sem ajuda. Depois da recompensa, observar se escolhe repetir, explorar ou encerrar, sem sugerir uma opção. Registrar dificuldades e feedback conforme a seção 9. Aplicar as proteções da seção 8 em qualquer teste com crianças.

Após a validação manual da demonstração, retomar as entregas pendentes da tabela. Uma entrega parcial mantém a etapa correspondente em aberto. Contas, multiplayer, chat, duelos e os demais institutos ficam para depois da demonstração.

### Pendências que aguardam créditos

Partes que precisam gerar modelos ou gastar créditos e ficaram para depois (BLOCKED). Retomar só quando o responsável confirmar que os créditos voltaram:

- Etapa 08: gerar as meninas girl_01, girl_03 e girl_04 (imagens de referência em `.claude/artifacts/characters/girl/`) e completar a etapa.
- Etapa 12: repetir a revisão das animações nas skins novas.
- Etapa 13: repetir o benchmark com todas as skins do catálogo.
- Etapa 14: conjunto de modelos 3D da cidade (terreno, vegetação, fachadas e objetos).
- Etapas 15, 16 e 17 (praça, câmera urbana e ambientação), que dependem da cidade da etapa 14.
- Etapas 23, 24 e 32 (exteriores, interiores e conteúdo dos institutos).
- Qualquer outra etapa que precisar de modelos novos entra nesta lista quando for a etapa atual.

### Benchmark de personagens da etapa 13

No ambiente stag, o menu do mapa tem, junto do painel de desempenho, o botão "Personagens de teste", que alterna entre 0, 5, 10 e 20 personagens extras na cena. Eles usam em rodízio as skins que já têm modelo, cópias dos modelos já montados (compartilham texturas e geometria), e ficam em volta do ponto de partida do avatar: uns andando e correndo em círculos, outros dançando ou parados, cada um com seu próprio mixer de animação. Não têm física, apelido nem rede. O painel de desempenho mostra também a quantidade de personagens extras e a memória do app (RSS), e o log `world_performance` registra os mesmos números a cada 5 segundos. Metas: com 10 personagens, 60 FPS no Galaxy J7 Neo e no iPhone 6s e 30 FPS ou mais nos intermediários, abaixo de 100 chamadas de desenho por quadro; com 20, sem travamentos perceptíveis. Medir em profile ou release. Se a meta não for atingida, propor ao responsável as otimizações (texturas menores, LOD, animação pausada fora da câmera, menos ossos) antes de aplicar, porque mexem na arte. Gerar mais modelos e objetos fica para depois, quando houver créditos do Tripo.

### Revisão de animações da etapa 12

No ambiente stag de desenvolvimento, `--dart-define=REVIEW_ANIMATIONS=true` troca o login pela revisão, que abre depois do carregamento do jogo. A ferramenta usa o catálogo local inteiro, sem cadastro, seleção de conta ou gravação de skin. Permite trocar de personagem, escolher movimento, pausar, repetir, reduzir a velocidade e inspecionar com a câmera. O fluxo normal do jogador permanece separado. Enquanto faltarem os modelos da etapa 08, testar apenas os GLBs existentes. Não gerar personagens nesta revisão. Quando o catálogo estiver completo, repetir os testes e a inspeção visual de todas as combinações antes de aprovar a etapa 12.

### Entregas do MVP completo

| Etapa | Entrega | Validação manual | Estado |
| --- | --- | --- | --- |
| 01 | Cena local 3D em Flutter e three_js desde a primeira entrega | Abrir sem rede e comparar cores vivas, volumes, toon shading e enquadramento com a seção 4 | APPROVED |
| 02 | Guia visual e interface básica | Aprovar paleta, iluminação, contraste, tipografia, escala e botões diante da cena 3D | APPROVED |
| 03 | Pipeline de skins Tripo → Mixamo → GLB com a primeira skin de menino e de menina | Girar as skins no app, tocar as animações e aprovar fidelidade à imagem de referência, rosto, cabelo, mãos, silhueta e orçamento | APPROVED |
| 04 | Clareira jogável com avatar 3D, controles na tela e câmera livre em terceira pessoa | Explorar com direcional, toque e teclado; girar, inclinar, aproximar com pinça e conferir o destino dos toques e a transparência dos controles | APPROVED |
| 05 | Animações esqueléticas: repouso, andar, correr, pular, acenar, dançar, sim e não | Conferir apoio dos pés, balanço dos braços, pulo, gestos e transições naturais | APPROVED |
| 06 | Movimentação em 360° e validação da área piloto | Testar curvas, ângulos intermediários e mudanças de ritmo. Comparar com as três referências e medir a meta de 60 FPS em aparelhos compatíveis | APPROVED |
| 07 | Catálogo de skins gratuitas: 4 meninos e a base | Ver as quatro skins animadas e aprovar diversidade, fidelidade e deformação | APPROVED |
| 08 | Catálogo de skins gratuitas: 4 meninas e a base | Ver as quatro skins animadas e aprovar diversidade, fidelidade e deformação | BLOCKED (incompleta, aguardando créditos do Tripo) |
| 09 | Login visual (sem servidor) com cadastro por apelido, e-mail, senha e sexo, confirmação do e-mail por código e tela Escolha seu personagem: grade de skins, prévia e Entrar em SkooLand | Criar a conta com apelido, escolher a skin, entrar e voltar; conferir o filtro de skins pelo sexo da conta, as regras do apelido e a semelhança com o `DESIGN.md` | APPROVED |
| 10 | Persistência local da conta no cofre seguro do aparelho, com senha em hash e sal | Reabrir o app e conferir apelido e última skin | APPROVED |
| 11 | Assinatura VIP de teste (R$ 17,90/mês, sem cobrança real), suporte a skins VIP e troca de apelido a cada 3 meses | Ativar e cancelar o VIP de teste, conferir a confirmação do responsável, trocar o apelido e o bloqueio da próxima troca por 3 meses | APPROVED |
| 12 | Revisão das animações em todas as skins | Rodar as oito animações em cada skin e conferir deformação de cabelo, roupa e mãos. Aprovada parcialmente com as 7 disponíveis. Repetir com todas após concluir a etapa 08 | APPROVED |
| 13 | Benchmark de personagens | Visualizar várias skins animadas, avaliar FPS e memória. Feita só com as skins que já têm modelo; repetir o benchmark com as skins novas quando elas forem geradas (ver pendências) | APPROVED |
| 18 | Ambiente Supabase de desenvolvimento, Auth com e-mail e senha, envio real do código de confirmação do e-mail, perfil e acesso, com o sexo definido na criação da conta | Usar contas de teste, receber e confirmar o código por e-mail, validar permissões, fluxo etário e o sexo da conta | PENDING |
| 19 | Persistência Supabase da conta e apelido único no servidor | Trocar de dispositivo e recuperar apelido e skin; tentar um apelido já usado | PENDING |
| 20 | Presença multiplayer | Entrar com dois dispositivos e ver entrada/saída | PENDING |
| 21 | Movimento e skin remotos | Caminhar, voltar à seleção, entrar com outra skin e conferir a atualização em ambos | PENDING |
| 22 | Reconexão, carga progressiva e escala (seção 7.2) | Desligar rede, voltar, medir estabilidade e fanout; testar instâncias, área de interesse, orçamento de render e carga com clientes robôs até 1000 jogadores distribuídos | PENDING |
| 25 | Motor de desafios solo | Iniciar, concluir, falhar, reiniciar e validar resultado | PENDING |
| 26 | Convites e sessão em dupla | Aceitar/recusar, concluir juntos e testar abandono | PENDING |
| 27 | XP, níveis e cristais | Conferir recompensa, bônus de dupla e proteção contra duplicação | PENDING |
| 28 | Chat global com moderação | Testar mensagens permitidas, abusivas, dados pessoais, bloqueio e denúncia | PENDING |
| 29 | Mural comunitário | Publicar, moderar, visualizar e denunciar cartões | PENDING |
| 30 | Duelos | Aprovar regra antes de codificar; testar empate, vitória, derrota e abandono | PENDING |
| 31 | Música, ambientação e efeitos | Aplicar a escuta da seção 6.1, alternar faixas, ajustar volumes e testar o retorno do segundo plano | PENDING |
| 33 | Polimento e acessibilidade | Revisar jornada em aparelhos distintos e com redução de movimento | PENDING |
| 34 | Segurança, responsáveis e administração | Testar RLS, consentimento, exclusão, denúncias e resposta a abuso | PENDING |
| 14 | Conjunto de modelos 3D para a cidade | Comparar terreno, vegetação, fachadas e objetos com a área aprovada | BLOCKED (precisa gerar modelos, aguardando créditos) |
| 15 | Praça central jogável | Explorar lago, jardim, caminhos e mural físico | BLOCKED (precisa gerar modelos, aguardando créditos) |
| 16 | Câmera urbana, colisões e interação | Virar esquinas, testar obstáculos, visibilidade do avatar, interação e limites | BLOCKED (precisa gerar modelos, aguardando créditos) |
| 17 | Ambientação viva e transições | Avaliar água, vegetação, suavidade e conforto | BLOCKED (precisa gerar modelos, aguardando créditos) |
| 23 | Exteriores dos seis institutos | Explorar cidade e aprovar identidade de cada prédio | BLOCKED (precisa gerar modelos, aguardando créditos) |
| 24 | Interiores e entrada/saída | Visitar os seis, testar transições e escala | BLOCKED (precisa gerar modelos, aguardando créditos) |
| 32 | Conteúdo mínimo dos seis institutos | Jogar atividades representativas solo e dupla; aprovar diversão e clareza | BLOCKED (precisa gerar modelos, aguardando créditos) |
| 35 | Builds Android e iOS, validação integrada e beta fechado | Gerar e instalar os builds Android e iOS, executar a jornada completa em aparelhos reais, medir desempenho, aprovar ou corrigir | PENDING |

Ao registrar uma validação em `.claude/artifacts/`, incluir o identificador da etapa, versão ou commit, comando de execução, dispositivo, testes e resultados, roteiro manual, métricas, limitações, feedback e correções. Registrar a data de aprovação quando o usuário a conceder e atualizar o estado na tabela desta seção. Testes automatizados por si só não aprovam uma etapa.

## 11. Critério de MVP completo

Criar conta protegida, criar conta com apelido, escolher a skin, explorar praça e seis institutos, ver outros jogadores, concluir desafios solo/dupla, receber XP, duelar conforme regra aprovada, usar chat global e mural moderados, experimentar a ambientação sonora da seção 6.1 e retornar com progresso preservado. Sem falhas críticas conhecidas, com desempenho medido, proteção infantil validada e aprovação manual de todas as etapas. Conteúdo adicional, novas cidades, economia complexa e demais funcionalidades ficam fora do MVP. Não há laboratório independente, trios ou comunicação privada.

## 12. Decisões pendentes e limites

Decidir, após as medições da etapa 22, entre manter o movimento no Supabase Realtime ou usar um servidor de jogo dedicado (seção 7.2). Confirmar orientação, faixas etárias e fluxo legal de responsáveis, regra de duelo, progressão geral versus por instituto, valores de XP, escala de assets, regras da assinatura VIP e das skins VIP, revisão legal do sexo da conta, do apelido e da coleta de e-mail de menores (consentimento dos responsáveis), licença comercial do plano do Tripo,  e capacidade/custo Realtime. Avaliar se o Flutter com three_js atinge a qualidade visual das skins ou se a engine deve mudar (Unity ou Godot); a decisão é do responsável e altera a seção 7. As escolhas de dimensões, estrutura de dados e ordem detalhada do roadmap são propostas técnicas a validar. A qualidade do rig automático e a consistência das skins geradas por IA ainda não foram demonstradas; o protótipo executável é o gate antes de produzir em escala. Nenhum código ou teste do jogo foi executado na elaboração deste documento.
