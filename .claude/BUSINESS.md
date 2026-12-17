# KidAI — Documento Master

**Versão 1.0.0 \| Mundo: KidLand \| Brasil · pt-BR \| Android e iOS**

## 1. Visão e princípios

KidAI é um jogo educativo e social multiplayer 3D. KidLand é uma cidade acolhedora onde crianças exploram, personalizam personagens, convivem e aprendem jogando. Não é uma plataforma de cursos. Público-alvo principal de 9 a 15 anos, podendo alcançar idades próximas, com conteúdo e proteção adequados à idade. A arte, os textos e a interface falam com essa faixa: maduros o bastante para pré-adolescentes, sem visual de primeira infância.

**Quality First. Content Later.** Priorizar arte, customização, fluidez, acessibilidade, diversão e estabilidade antes de volume de conteúdo. Segurança e privacidade são requisitos desde o início. O MVP deve ser pequeno, consistente e expansível. Não prometer ausência absoluta de latência ou travamentos: medir e corrigir.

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

## 3. Personagens e customização

Pilar prioritário. Customização gratuita, livre, ilimitada, a qualquer momento, sem moeda, XP, nível, cooldown ou vantagens competitivas. Prévia imediata, salvar aparência e sincronizar com outros jogadores. Permitir desequipar acessórios e luvas; roupa básica sempre disponível.

| Categoria  | Configuração                                                 |
|------------|--------------------------------------------------------------|
| Corpo      | Masculino ou feminino, design padronizado                    |
| Pele       | Tons variados (proposta de inclusão)                         |
| Olhos      | Modelo e cor                                                 |
| Cabelo     | Modelo e cor                                                 |
| Superior   | Camisa, camiseta, moletom                                    |
| Inferior   | Short, bermuda, calça                                        |
| Pés        | Tênis, sandália, tamanco                                     |
| Mãos       | Luvas e similares                                            |
| Acessórios | Fones, bonés, correntes e outros; máximo de três simultâneos |

Cores de roupas e acessórios por máscaras são uma proposta para ampliar variedade sem multiplicar desenhos. Não vincular roupas ao sexo quando forem visualmente compatíveis. Validar encaixes e conflitos de acessórios; explicar visualmente por que uma combinação não cabe. Catálogo sem quantidade rígida até aprovação do protótipo.

### 3.1 Personagem, câmera e movimentação em tempo real

A câmera livre em terceira pessoa acompanha o avatar em perspectiva. Permitir girar ao redor dele, ajustar a inclinação e aproximar ou afastar a câmera. Preservar a visão do personagem junto a árvores, paredes e esquinas. Após girar ou alterar o zoom, o toque deve continuar levando ao ponto escolhido no chão.

A movimentação é contínua em 360°, orientada pela câmera. Testar trajetórias curvas, diagonais e ângulos intermediários. Manter a velocidade independente da direção. O passeio automático em oito direções serve para comparar movimentos. No controle manual, o avatar pode assumir qualquer orientação.

Usar um esqueleto 3D por avatar. Compartilhar esqueletos entre corpos de proporções compatíveis. Roupas e cabelo acompanham o movimento, com âncoras para acessórios. Validar ombros, mangas, cotovelos, punhos, joelhos e pés de todos os ângulos, inclusive no zoom máximo. Evitar frestas e interseções entre corpo e roupa.

Iniciar andando. Alternar caminhada e corrida por botão ou correr temporariamente com Shift. Aplicar ambos os ritmos ao teclado, toque e passeio automático. Interpolar poses, preservar a fase da passada nas curvas e mudanças de ritmo e sincronizar os pés com a distância percorrida. Alternar braços e pernas em oposição e flexionar mais os cotovelos na corrida. Ao parar, preservar a última orientação e apoiar ambos os pés. A redução de movimento desativa a respiração no repouso e atenua movimentos da câmera.

Os sete gestos locais usam o mesmo modelo 3D. Em Tchau, abrir a palma e articular o punho. Em Sim e Não, mover a cabeça vertical e lateralmente, respectivamente. Incluir Festa, Dança, Carinho e Surpresa. Virar o avatar para a câmera durante o gesto, interromper ao andar e usar uma pose estática temporária com redução de movimento.

## 4. Direção e produção artística

### 4.1 Referências visuais obrigatórias

Desde a etapa 01, avaliar a fidelidade do KidLand às três referências em conjunto. Cada uma orienta aspectos específicos da experiência.

| Referência | O que aplicar no KidLand | Como avaliar |
| --- | --- | --- |
| PK XD | Cores vivas, formas arredondadas, avatares expressivos, personalização e espaços sociais acolhedores | Distinguir o avatar, a roupa e os pontos de encontro à distância normal de jogo |
| Pokémon Violet | Exploração livre em terceira pessoa, natureza estilizada e sensação de espaço | Percorrer trilhas, girar a câmera e reconhecer caminhos entre árvores e áreas abertas |
| Pokémon Legends Z-A | Cidade cartoon detalhada, fachadas distintas, praças e movimento integrado ao ambiente | Reconhecer destinos pelas silhuetas dos prédios e acompanhar o avatar ao virar esquinas |

A pasta `.claude/artifacts/` reúne as referências do projeto, geralmente imagens ou dicas. As imagens abaixo mostram como deve ser a arte do jogo. Consultá-las junto com a tabela acima ao criar ou avaliar personagens, cenários e interface.

| Arquivo | O que orienta |
| --- | --- |
| `.claude/artifacts/character.png` | Estilo, cores, expressões e variedade de opções de customização dos avatares. As proporções infantis dela não valem: seguir as da seção 4 |
| `.claude/artifacts/character_2.png` | Interface de customização simples, legível e com prévia do avatar |
| `.claude/artifacts/world.png` | Organização da praça central, do lago, dos caminhos e dos seis institutos ao redor |
| `.claude/artifacts/world_2.png` | Clima acolhedor da cidade, vegetação, mobiliário urbano e pontos de encontro |
| `.claude/artifacts/renderizacao-3d-de-menino-de-desenho-animado_23-2150797600.avif` | Corpo-base do menino: cerca de 5 cabeças, rosto expressivo com olhos grandes, pálpebra marcada, sobrancelhas grossas, nariz arredondado, cabelo com topete e tênis robustos. Imagem de terceiros, só referência |
| `.claude/artifacts/desenho-detalhado-de-personagens-d-menina-cabelo-curto-e-capuz-preto-uma-garota-vestindo-sapatos-laranja-se-coloca-sobre-um-fundo-300885577.webp` | Corpo-base da menina: cerca de 5 cabeças, cabelo chanel com pontas viradas e franja de lado, cílios, roupa casual com shorts e meias. Imagem de terceiros, só referência |
| `.claude/artifacts/Girl.blend` (+ `tEXTURE/`) | Arquivo próprio da equipe. Referência só de técnica: malha leve, rosto em textura e esqueleto completo. O estilo visual segue os PNGs e a seção 4 |

Criar personagens, mapas, edifícios, símbolos e interface originais do KidLand. Usar as referências para orientar proporções, cores, iluminação e movimento. Preservar a identidade própria do jogo e os direitos de terceiros.

### 4.2 Acabamento e validação

Adotar cartoon 3D em tempo real, cores vivas e harmoniosas, silhuetas claras e volumes arredondados. Usar toon shading com faixas de luz e sombra legíveis, iluminação suave e sombras de contato. Destacar o avatar e as interações pelo contraste com o ambiente. Manter a interface simples, legível e sem excesso de estímulos. Os personagens são pré-adolescentes estilizados, com cerca de 5 cabeças de altura: rosto oval com queixo definido, olhos amendoados expressivos, pescoço visível, membros longos e roupas atuais da faixa de 9 a 15 anos. Evitar proporções chibi e elementos de primeira infância. Existem dois corpos-base, menino e menina, cada um com uma roupa base simples; roupas, penteados e acessórios são peças de customização aplicadas sobre esses corpos.

Criar no Blender personagens expressivos com cabelo volumoso, roupas personalizáveis, animações esqueléticas e cenários estilizados. Manter as fontes editáveis, a escala comum e o pivô dos pés no chão. Exportar malhas, materiais, esqueleto e animações para renderização em tempo real. Guardar os arquivos 3D em `assets/`: os personagens exportados em `assets/characters/*.glb` e as fontes editáveis em `assets/characters/blender/*.blend`, fora do pacote do app. Gerar os modelos por scripts Python versionados em `scripts/art/`, executados com `blender --background`. Cada corpo-base completo, com contorno, fica em até 40 mil triângulos; versões mais leves para muitos jogadores na tela serão definidas na etapa de multiplayer. Mãos com cinco dedos, olhos 3D (globo, íris, pupila, brilho, pálpebra e linha de cílios), nariz, orelhas e cabelo em mechas são modelados. Sobrancelhas, boca, bochechas e sardas ficam numa textura de rosto gerada pelo script (`assets/characters/textures/<modelo>_face.png`, com transparência, embutida no GLB, material `face`) sobre a pele, para que o tom de pele continue customizável; o restante usa cores sólidas. O esqueleto tem raiz, quadril, coluna em três partes, pescoço, cabeça, clavículas, braços, antebraços, mãos, dedos com duas falanges, coxas, canelas, pés e dedos dos pés; cabelos longos de customização ganham correntes de ossos próprias. Exportar o contorno dos modelos como casco invertido (normais viradas para dentro) com o material `outline`, e as demais cores como materiais nomeados, convertidos para toon shading no app. O Blender pode ser usado pelo MCP `blender-mcp`, registrado em `.mcp.json` na raiz, para modelar e revisar com o Blender aberto e o add-on conectado (porta 9876). Os modelos finais continuam saindo dos scripts versionados em `scripts/art/`, para serem gerados de novo pela linha de comando. A Poly Haven (CC0, gratuita) fica ativa no add-on para texturas, HDRIs e modelos de apoio; registrar no catálogo de assets todo recurso dela que entrar no app. Não usar Meshy, Hyper3D, Tripo, Hunyuan3D, Sketchfab nem outros serviços pagos de geração ou de assets; manter essas integrações desligadas. A validação visual é sempre manual, feita pelo usuário. Reservar ilustrações 2D para a interface e materiais de apoio.

Desde a primeira cena, comparar a área jogável com as referências em repouso e em movimento. Registrar os aspectos avaliados, as diferenças percebidas e os ajustes solicitados. Antes de ampliar o mundo ou produzir o catálogo em escala, obter aprovação manual de uma pequena área jogável com acabamento próximo ao final. Conferir as transições entre repouso, caminhada e corrida, a câmera e a leitura das rotas. A meta é 60 FPS em dispositivos compatíveis, medidos conforme a seção 8.

Registrar no catálogo a origem, autoria, licença, versão, caminho da fonte e do arquivo exportado e situação de aprovação de cada recurso. Verificar direitos de uso comercial antes da distribuição. Não contratar ferramentas pagas antes de validar a necessidade.

## 5. Sistemas de aprendizado e progressão

Motor de desafios orientado a dados: id, instituto, dificuldade, versão, instruções, modalidade, tipo de mecânica, configuração, critérios de conclusão e recompensa. Conteúdo novo compatível com mecânicas existentes pode ser publicado via Supabase sem nova versão do app; mecânicas novas exigem código. Validar esquema e versionar conteúdo. Começar com associação, escolha, sequência e atividades colaborativas simples (propostas). Evitar depender de IA generativa em tempo real no MVP.

XP por conclusão; níveis Iniciante (verde, Nv.1), Intermediário (azul, Nv.2), Avançado (roxo, Nv.3), badges cristalinos e nickname. Progressão geral e por instituto é proposta pendente; limiares e valores de XP serão aprovados antes de implementar. Não depender só da cor para comunicar nível.

Duelos de conhecimento na praça com convite, perguntas, respostas, resultado e recompensa validados no backend. Perder um duelo preserva o XP de aprendizado. Não há transferência de XP entre jogadores. Pontos competitivos separados continuam em avaliação. Definir recompensas, limites, empate, abandono e prevenção de conluio antes da implementação. Sem apostas ou dinheiro real.

## 6. Comunidade e áudio

Somente chat global moderado. Não há DM, chat privado, chat de dupla, voz ou vídeo. Canais técnicos de atividades não são canais de conversa. Mural público na praça com cartões, nickname, conquistas e frases positivas. Expressões emocionais opcionais, sem exposição sensível; proposta de usar mensagens predefinidas inicialmente. Moderar antes da distribuição, impedir dados de contato, assédio, discriminação e conteúdo impróprio; denúncias, bloqueio/mute, limites de frequência e revisão humana. Não depender exclusivamente de filtro de palavras.

### 6.1 Identidade sonora de KidLand

A sonorização deve tornar KidLand um lugar cativante e aconchegante, que dê vontade de explorar e ao qual seja gostoso voltar. Música, sons do ambiente e efeitos das ações devem trabalhar juntos para criar uma experiência imersiva. O clima muda com a atividade, mantendo uma identidade musical reconhecível em toda a cidade.

- **Exploração e descanso.** Usar melodias alegres e leves ao explorar e arranjos mais calmos nos espaços de descanso. Deixar pausas para ouvir o ambiente. Na praça, por exemplo, a água do lago ganha presença à medida que a criança se aproxima e se mistura ao som das folhas e dos pássaros.
- **Movimento e interação.** Sincronizar os passos com o contato dos pés no chão. Variar o ritmo entre caminhada e corrida e o timbre conforme a superfície. Tocar um botão, trocar uma peça de roupa ou concluir um gesto deve produzir uma resposta curta, agradável e satisfatória.
- **Aprendizado e conquistas.** Dar a cada instituto uma sonoridade própria. Durante os desafios, manter a música discreta para favorecer a concentração. Celebrar descobertas e conquistas com pequenas frases musicais. Quando a criança errar, usar um sinal gentil que convide a tentar novamente.
- **Conforto e imersão.** Fazer transições suaves entre áreas, equilibrar os volumes e variar efeitos frequentes. Evitar picos bruscos, repetições cansativas e excesso de sons simultâneos, especialmente quando vários jogadores estiverem próximos.

Manter a biblioteca de músicas pré-geradas por IA com direitos verificados, sem geração musical em tempo real ou promessas clínicas de bem-estar. Oferecer controles independentes de música e efeitos. Toda informação importante transmitida por som também deve ser perceptível com o áudio desligado.

**Validação de escuta.** Na etapa 31, percorrer a praça andando e correndo, aproximar-se e afastar-se do lago, entrar em um instituto e jogar um desafio com erro, nova tentativa e conquista. Verificar se os sons identificam os lugares, acompanham as ações e continuam agradáveis após várias repetições. Conferir as transições, a clareza dos efeitos em espaços movimentados e a compreensão da atividade com o áudio desligado.

## 7. Arquitetura

Flutter mantém a interface, navegação, acessibilidade, entrada e ciclo de vida. O pacote three_js renderiza o mundo, a câmera e o personagem 3D. A lógica de movimento fica em Dart. Flame pode apoiar componentes auxiliares do jogo. Supabase: Auth, PostgreSQL, Realtime, Storage, RLS, RPC e Edge Functions quando necessário. Sem servidor WebSocket próprio, Redis, RabbitMQ, FastAPI ou microsserviços. Ferramentas locais de arte não integram infraestrutura de produção.

Estrutura obrigatória do projeto. Dentro de cada módulo de `lib/core/`, `lib/game/` e `lib/features/`, organizar os arquivos pelas pastas e convenções de nomes da development (`.claude/DEVELOPMENT.md`), acrescidas de `configs` (configurações estáticas) e `failures` (exceções). `lib/core/` cumpre o papel de `commons` da development, inclusive o design system em `lib/core/theme/`. O que esta estrutura não cobrir segue a development.

    lib/app/                  # inicialização e navegação
    lib/core/                 # contratos e serviços compartilhados (env, injection, log, notifier, theme)
    lib/game/world/           # mapa, câmera, colisões
    lib/game/character/       # rig, attachments, animações, compositor
    lib/game/multiplayer/     # conexão e sincronização
    lib/features/             # auth, wardrobe, institutes, challenges,
                              # progression, duels, chat, mural, music, settings
    assets/                   # arquivos 3D, atlas, mapas, áudio e catálogo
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

A interface usa o pacote `material_ui`, substituto do `package:flutter/material.dart` descontinuado no Flutter 3.50, personalizado pelo tema do KidLand em `lib/core/theme/`. A tipografia é a Nunito, fonte variável embutida em `assets/fonts/` com licença OFL, sem download em tempo de execução. Os pesos são definidos no tema pelo eixo `wght`. A paleta é única para a interface e para a cena 3D: os tons-base ficam em `lib/core/theme/configs/theme_palette_config.dart`, e as cores da interface e do mundo derivam deles. A cena só define à parte os tons próprios do cenário, como troncos, folhagens, pedras e pele.

O three_js e outras APIs externas que exigem tipos nullable são a única exceção à regra de evitar null da development. Isolar esse uso nos services que adaptam essas APIs e expor somente tipos não nulos ao restante do código.

Modelo de dados proposto: profiles (nickname e aparência pública mínima), private_accounts (dados restritos), guardian_consents, cosmetics, character_appearances, institutes, challenge_definitions, challenge_sessions, challenge_participants, xp_ledger, progression, duels, chat_messages, mural_posts, reports, moderation_actions. Separar dados públicos e privados. Versionar migrations e catálogo. Usar transações e chaves de idempotência para XP; nunca aceitar resultado ou recompensa arbitrária do cliente. RLS com testes de acesso indevido, credenciais privilegiadas somente no backend. Dados pessoais e consentimento conforme revisão legal.

### 7.1 Multiplayer

Supabase Realtime via WebSocket persistente, canais lógicos por região/instância e atividade. Broadcast para movimento efêmero, Presence para entrada/saída e presença, banco para estado durável. Não gravar cada posição no PostgreSQL. Mensagens de movimento com sequência, posição, direção e animação; validar limites, descartar eventos antigos, interpolar remotos. Cliente local não espera rede. Aparência sincronizada por IDs e cores, não imagens. Realtime não é servidor autoritativo de movimento; aceitar essa limitação para mundo social, nunca para XP ou resultados. Usar canais autorizados, evitar confiar em identidade declarada pelo payload.

Proposta inicial: 5–10 atualizações/s por jogador ativo, envio por mudança, reduzir em repouso; medir fanout (N × (N−1) × frequência), limites e custo real do plano. Testar 2, 10, 20 e 30 jogadores progressivamente, sem prometer capacidade antes de medir. Dividir regiões/instâncias se necessário. Chat global é único canal social; moderar no backend antes de publicar. Reconectar, ressincronizar estado, limpar subscriptions e evitar duplicação. Atividades em dupla têm sessão autorizada e estado validado.

## 8. Qualidade e segurança

Meta 60 FPS em dispositivos compatíveis, frame budget aproximado 16,67 ms; medir em profile/release em aparelhos reais, inclusive de entrada. Cache, atlas, culling, carregamento antecipado, pooling apenas quando necessário, evitar alocações e I/O no update/render, limitar animações fora da câmera. Medir frame times, memória, consumo de rede e estabilidade em sessões prolongadas. Testar perda de conexão e retorno do background. Orientação horizontal é proposta a confirmar. Interface com áreas de toque amplas, texto legível, contraste, instruções simples, feedback imediato, redução de movimento, controles de áudio e alternativas a sinais apenas sonoros ou cromáticos. Usar semântica Flutter nas interfaces e alternativas acessíveis para interações do mundo.

Proteção infantil desde a fundação: LGPD, ECA e demais normas aplicáveis; revisão jurídica antes do lançamento. Melhor interesse da criança, minimização de dados, participação dos responsáveis e consentimento quando exigido, faixas etárias adequadas, exclusão e retenção limitada, controle de acesso, moderação e resposta a incidentes. Sem publicidade comportamental ou coleta desnecessária. Testes sociais iniciais somente com contas de teste/adultos autorizados; não liberar para crianças antes de validar proteções. Sem exposição pública de idade, localização ou contatos. Não registrar conteúdo sensível desnecessariamente em logs.

## 9. Protocolo obrigatório de desenvolvimento

Cada etapa tem escopo pequeno, entrega executável e validação manual. Estados: PENDING, IN_PROGRESS, AWAITING_VALIDATION, CHANGES_REQUESTED, APPROVED. Somente o usuário autoriza APPROVED após rodar e testar. Agente implementa apenas etapa atual, executa format/analyze/test e testes pertinentes, informa comandos para rodar, alterações, limitações, decisões e roteiro manual. Não alegar execução que não ocorreu. Registrar feedback, corrigir e repetir; não avançar automaticamente. Mudanças em etapas aprovadas exigem autorização. Sem dependências ou expansão de escopo sem aprovação.

## 10. Roadmap executável

Esta seção é a única fonte oficial do roadmap. Consultar e atualizar a tabela abaixo para acompanhar as entregas, os critérios de validação e o estado de cada etapa. Começar pela etapa 01. Todas as etapas começam em `PENDING` e cada avanço exige aprovação explícita do usuário, conforme a seção 9.

Desde a etapa 01, seguir a seção 3.1 para câmera e movimentação, a seção 4 para direção artística e referências visuais obrigatórias e a seção 8 para qualidade, segurança, acessibilidade e desempenho.

Guardar os artefatos, como relatórios de validação, histórico de entregas e catálogo de assets, na pasta `.claude/artifacts/`. Identificar a etapa correspondente em cada registro de validação. Manter as regras e o andamento do projeto neste documento.

Plataforma de testes: durante o desenvolvimento, executar e validar somente no macOS (`fvm flutter run -d macos --dart-define-from-file=envs/stag.json`). As medições de desempenho e os testes multiplayer das etapas anteriores à 35 usam o macOS como referência, inclusive com duas instâncias do app. Os builds Android e iOS ficam para a preparação de produção, na etapa 35, quando as medições em aparelhos reais da seção 8 passam a valer.

### Primeiro marco — demonstração local de KidLand

Priorizar uma partida curta e completa antes da infraestrutura online. Começar pela etapa 01 e antecipar apenas o necessário das etapas abaixo. A numeração da tabela permanece como referência para o MVP completo.

1. Validar o personagem 3D com um avatar, repouso, caminhada, corrida, interação, movimento em 360° e poucas opções de roupa e cabelo. Conferir encaixes em movimento antes de ampliar o catálogo (02 a 13).
2. Explorar uma praça pequena com água e vegetação animadas e entrar no Instituto de Matemática (14 a 17 e 23 a 24).
3. Resolver um desafio solo, poder tentar novamente, receber uma recompensa visual e voltar à praça ou repetir a atividade (25 e 27). A recompensa local não gera XP na conta nem restringe a personalização.

Validar se o jogador encontra o instituto, entende a atividade e consegue concluí-la sem ajuda. Depois da recompensa, observar se escolhe repetir, explorar ou encerrar, sem sugerir uma opção. Registrar dificuldades e feedback conforme a seção 9. Aplicar as proteções da seção 8 em qualquer teste com crianças.

Após a validação manual da demonstração, retomar as entregas pendentes da tabela. Uma entrega parcial mantém a etapa correspondente em aberto. Contas, multiplayer, chat, duelos e os demais institutos ficam para depois da demonstração.

### Entregas do MVP completo

| Etapa | Entrega | Validação manual | Estado |
| --- | --- | --- | --- |
| 01 | Cena local 3D em Flutter e three_js desde a primeira entrega | Abrir sem rede e comparar cores vivas, volumes, toon shading e enquadramento com a seção 4 | APPROVED |
| 02 | Guia visual e interface básica | Aprovar paleta, iluminação, contraste, tipografia, escala e botões diante da cena 3D | APPROVED |
| 03 | Modelos-base masculino e feminino no Blender | Girar os modelos e aprovar proporções, expressões, cabelo e silhuetas | AWAITING_VALIDATION |
| 04 | Clareira jogável com avatar 3D e câmera livre em terceira pessoa | Explorar, girar, inclinar, aproximar e conferir o destino dos toques | PENDING |
| 05 | Animações esqueléticas de repouso, caminhada, corrida e gestos | Conferir apoio dos pés, balanço dos braços e transições naturais | PENDING |
| 06 | Movimentação em 360° e validação da área piloto | Testar curvas, ângulos intermediários e mudanças de ritmo. Comparar com as três referências e medir a meta de 60 FPS em aparelhos compatíveis | PENDING |
| 07 | Olhos, cabelo, cores e pele proposta | Trocar modelos e cores, verificar alinhamento | PENDING |
| 08 | Roupas superiores e inferiores | Testar peças nos dois corpos e em movimento | PENDING |
| 09 | Calçados e mãos | Testar encaixes e animações | PENDING |
| 10 | Acessórios e limite de três | Equipar, remover, tentar quarto e conflitos | PENDING |
| 11 | Interface completa de customização | Alterar tudo livremente, conferir prévia e facilidade | PENDING |
| 12 | Catálogo inicial e persistência local | Reabrir app e conferir aparência; aprovar variedade | PENDING |
| 13 | Benchmark do Character Engine | Visualizar vários avatares, avaliar FPS e memória | PENDING |
| 14 | Conjunto de modelos 3D para a cidade | Comparar terreno, vegetação, fachadas e objetos com a área aprovada | PENDING |
| 15 | Praça central jogável | Explorar lago, jardim, caminhos e mural físico | PENDING |
| 16 | Câmera urbana, colisões e interação | Virar esquinas, testar obstáculos, visibilidade do avatar, interação e limites | PENDING |
| 17 | Ambientação viva e transições | Avaliar água, vegetação, suavidade e conforto | PENDING |
| 18 | Ambiente Supabase de desenvolvimento, Auth, perfil e acesso | Usar contas de teste, validar permissões e fluxo etário | PENDING |
| 19 | Persistência Supabase da aparência | Trocar dispositivo e recuperar configuração | PENDING |
| 20 | Presença multiplayer | Entrar com dois dispositivos e ver entrada/saída | PENDING |
| 21 | Movimento e aparência remotos | Caminhar e customizar, conferir atualização em ambos | PENDING |
| 22 | Reconexão e carga progressiva | Desligar rede, voltar, medir estabilidade e fanout | PENDING |
| 23 | Exteriores dos seis institutos | Explorar cidade e aprovar identidade de cada prédio | PENDING |
| 24 | Interiores e entrada/saída | Visitar os seis, testar transições e escala | PENDING |
| 25 | Motor de desafios solo | Iniciar, concluir, falhar, reiniciar e validar resultado | PENDING |
| 26 | Convites e sessão em dupla | Aceitar/recusar, concluir juntos e testar abandono | PENDING |
| 27 | XP, níveis e cristais | Conferir recompensa, bônus de dupla e proteção contra duplicação | PENDING |
| 28 | Chat global com moderação | Testar mensagens permitidas, abusivas, dados pessoais, bloqueio e denúncia | PENDING |
| 29 | Mural comunitário | Publicar, moderar, visualizar e denunciar cartões | PENDING |
| 30 | Duelos | Aprovar regra antes de codificar; testar empate, vitória, derrota e abandono | PENDING |
| 31 | Música, ambientação e efeitos | Aplicar a escuta da seção 6.1, alternar faixas, ajustar volumes e testar o retorno do segundo plano | PENDING |
| 32 | Conteúdo mínimo dos seis institutos | Jogar atividades representativas solo e dupla; aprovar diversão e clareza | PENDING |
| 33 | Polimento e acessibilidade | Revisar jornada em aparelhos distintos e com redução de movimento | PENDING |
| 34 | Segurança, responsáveis e administração | Testar RLS, consentimento, exclusão, denúncias e resposta a abuso | PENDING |
| 35 | Builds Android e iOS, validação integrada e beta fechado | Gerar e instalar os builds Android e iOS, executar a jornada completa em aparelhos reais, medir desempenho, aprovar ou corrigir | PENDING |

Ao registrar uma validação em `.claude/artifacts/`, incluir o identificador da etapa, versão ou commit, comando de execução, dispositivo, testes e resultados, roteiro manual, métricas, limitações, feedback e correções. Registrar a data de aprovação quando o usuário a conceder e atualizar o estado na tabela desta seção. Testes automatizados por si só não aprovam uma etapa.

## 11. Critério de MVP completo

Criar conta protegida, customizar livremente, explorar praça e seis institutos, ver outros jogadores, concluir desafios solo/dupla, receber XP, duelar conforme regra aprovada, usar chat global e mural moderados, experimentar a ambientação sonora da seção 6.1 e retornar com progresso preservado. Sem falhas críticas conhecidas, com desempenho medido, proteção infantil validada e aprovação manual de todas as etapas. Conteúdo adicional, novas cidades, economia complexa e demais funcionalidades ficam fora do MVP. Não há laboratório independente, trios ou comunicação privada.

## 12. Decisões pendentes e limites

Confirmar orientação, faixas etárias e fluxo legal de responsáveis, regra de duelo, progressão geral versus por instituto, valores de XP, escala de assets, catálogo inicial, compatibilidade de peças e capacidade/custo Realtime. As escolhas de dimensões, máscaras de cor, estrutura de dados e ordem detalhada do roadmap são propostas técnicas a validar. A qualidade do rig próprio e a consistência da arte gerada por IA ainda não foram demonstradas; o protótipo executável é o gate antes de produzir em escala. Nenhum código ou teste do jogo foi executado na elaboração deste documento.
