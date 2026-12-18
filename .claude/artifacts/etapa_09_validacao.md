# Etapa 09 — Login visual e Escolha seu personagem

Situação: APPROVED em 18/12/2026, pelo responsável, condicionada aos ajustes finais (botões, travamento ao voltar do jogo, carregamento e `DESIGN.md`).

## O que mudou

- **Conta é o personagem:** não existe criar nem excluir personagem.
- **Cadastro:**
  - pede apelido, e-mail, senha e os botões Menino ou Menina, sem rótulo de sexo nem explicação;
  - ao criar, abre a tela "Confirme seu e-mail", e a conta só existe depois do código certo;
  - por enquanto nenhum e-mail é enviado: a tela mostra o código de demonstração (o envio real fica para a etapa 18);
  - dá para reenviar o código ou voltar ao cadastro.
- **Login:** e-mail e senha. No stag, abre já preenchido com a conta do menino.
- **Contas de teste:**
  - `menino@menino.com`, senha `menino`, apelido Menino;
  - `menina@menina.com`, senha `menina`, apelido Menina.
- **Campos:** sem requisitos nem contadores antes da hora. O erro aparece abaixo do campo só quando o que foi digitado está errado.
- **Botões:** nos formulários, só com texto; os de ação (HUD, voltar ao login) só com ícone. Nos campos, o ícone vem antes do texto.
- **Nickname:**
  - de 3 a 16 letras sem acento ou `_`;
  - único sem diferenciar maiúsculas;
  - bloqueia palavrões;
  - o campo fica verde com ✓ quando é válido e coral com ! no erro.
- **Escolha seu personagem** (layout no `DESIGN.md`, seção 06):
  - prévia 3D à esquerda, sobre um pedestal com céu liso;
  - no topo esquerdo, o botão de voltar ao login e o logo SkooLand;
  - à direita, o painel com os cartões das skins do sexo da conta, com retrato e nome do estilo;
  - o botão Entrar em SkooLand.
- **Escolha da skin:** a última skin usada vem marcada. Escolher um cartão troca a prévia. Entrar salva a skin e carrega a clareira.
- **Saída do jogo:**
  - no mapa, o botão de pessoas (canto superior direito) volta para a seleção;
  - na seleção, o botão de sair (topo esquerdo) volta ao login;
  - no login, o botão Fechar encerra o app. No iOS ele não aparece, porque o sistema não deixa o app se fechar.
- **Travamento ao voltar do jogo:** ao sair do mapa, o three_js liberava a cena inteira, inclusive a malha e a textura do avatar, que são compartilhadas com o modelo preparado no carregamento e com a prévia da seleção. Agora o avatar sai da cena antes da liberação, no mapa e na seleção.
- **Carregamento:** frases que se alternam a cada 3,5 s ("Que bom que você chegou! Estávamos te esperando..." e "Aqui você aprende enquanto joga.") e a versão do jogo, pequena, no canto inferior direito, lida da compilação.
- **Retratos:** recortados da folha que você mandou. Removi o modo `--portrait` do Blender.
- **Interface com cara de jogo:**
  - botões e ícones com volume: degradê, reflexo, base mais escura e sombra suave;
  - painéis de vidro: branco translúcido com desfoque;
  - cores vivas, muito branco e proporções menores;
  - textos azul-marinho;
  - campos creme com borda grossa e estados.
  - Vale para todas as telas: login, carregamento, controles do mapa e joystick.
- **Nome do jogo e da cidade:** SkooLand, em textos, título do app, pacote e bundle do macOS.
- **Design:** tudo de UI e UX está em `.claude/DESIGN.md`, inclusive o roteiro para implementar telas. A skill `skooland-ui` foi incorporada a ele e removida. A pasta `ui_ux` não é mais usada.
- **Carregamento:** a abertura do app monta os modelos 3D de todas as skins e os retratos. Depois do login, a escolha e o mapa usam cópias desses modelos, sem montar de novo.
- **No mapa:**
  - o nickname da conta (não o nome da skin) aparece acima da cabeça, em branco com sombra preta, e saiu do topo da tela;
  - o nome fica preso ao topo da cabeça do esqueleto e acompanha pulo e animações. Antes ele ficava nas pernas, porque a altura vinha da caixa do modelo, que dá só 0,18 m no modelo animado;
  - correr vem ligado por padrão; o botão desliga para andar devagar;
  - tocar ou clicar no chão não move mais o personagem: só os direcionais.
- **VIP:** as regras (R$ 29,90/mês, skins VIP, troca de nickname a cada 3 meses, sem exclusão) estão registradas na business. A implementação fica para a etapa 11.

## Como validar (stag)

1. Abrir o app e ver a barra do carregamento inicial passar por "Preparando personagens", com as frases se alternando e "1.0.0" no canto inferior direito.
2. Entrar com a conta já preenchida (`menino@menino.com` / `menino`).
3. Na seleção, conferir só skins de menino, com retrato e nome. Trocar de cartão e ver a prévia mudar sobre o pedestal.
4. Entrar em SkooLand e conferir:
   - "Menino" acima da cabeça (não nas pernas e não o nome da skin);
   - o nome acompanha ao andar, correr e pular;
   - correr ligado por padrão;
   - só os direcionais movem o personagem.
5. Tocar no botão de pessoas e conferir que volta sem travar e que a skin usada continua marcada. Entrar e voltar mais uma vez.
6. Tocar no botão de sair, voltar ao login e entrar de novo.
7. Repetir com `menina@menina.com` / `menina`.
8. Criar conta:
   - campos vazios não mostram requisitos;
   - digitar `Ana1` no apelido, `abc` no e-mail e `123` na senha e ver o erro abaixo de cada campo;
   - um apelido já usado (`Menino`) ou um e-mail já usado só falham ao tocar em Criar conta;
   - criar com dados válidos e escolher Menino ou Menina, sem rótulo de sexo.
9. Na confirmação:
   - um código errado mostra erro;
   - "Reenviar código" troca o código;
   - o código certo leva à seleção com o apelido novo, que aparece acima da cabeça no mapa.
10. Voltar ao login e tocar em Fechar: o app fecha.
11. Comparar as telas com o `DESIGN.md`.
