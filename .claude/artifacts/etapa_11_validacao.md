# Etapa 11 — VIP de teste, skins VIP e troca de apelido

Etapa aprovada pelo responsável em 18/12/2026 (APPROVED).

## O que mudou

- **VIP de teste** (R$ 17,90 por mês, sem cobrança real até a etapa 35):
  - vale um mês a partir da ativação e renova sozinho;
  - cancelar desliga a renovação e mantém o VIP até o fim do mês pago;
  - ativar pede antes a confirmação "Peça a um adulto responsável".
- **Seleção:** no topo, "Olá, <apelido>!" com o botão de editar. Não tem mais botão VIP fixo nem o nome SkooLand. Para conta VIP aparece o selo VIP amarelo, que abre a situação da assinatura.
- **Botão de editar:**
  - com VIP, abre a troca de apelido;
  - sem VIP, abre a tela de assinar o VIP.
- **Tela de assinar:** a oferta, com as vantagens, o valor (R$ 17,90 por mês) e o botão "Assinar VIP", que antes pede a confirmação do adulto responsável.
- **Tela VIP para quem já é VIP:** os dias para renovar (ou para terminar, se cancelada), a data, o valor e o botão "Cancelar assinatura" (ou "Voltar a renovar").
- **Troca de apelido:**
  - a primeira troca é liberada na hora; depois, uma a cada 3 meses, e a tela mostra a data da próxima;
  - o novo apelido segue as regras do cadastro, e o antigo fica livre.
- **Termo:** em textos e documentos, "nickname" passou a se chamar "apelido".
- **Skins VIP:** o catálogo já aceita marcar uma skin como VIP, mas nenhuma é VIP agora, porque não há créditos para gerar skins novas. Quando houver:
  - a skin VIP aparece com cadeado amarelo para quem não tem VIP e não pode ser escolhida;
  - se o VIP acabar, a conta volta para a primeira skin grátis.
- **Conta guardada:** o fim do período pago, a renovação e a data da última troca de apelido ficam no cofre seguro do aparelho.
- **Faces das skins:** imagens quadradas de 256 × 256 fornecidas pelo responsável, em `<número>_face.png` nos artefatos e em `assets/characters/`; o cartão mostra a face quadrada, com cantos arredondados pelo jogo. A folha `retratos.png` foi removida.
- **Jogo:**
  - saíram o guia visual e o passeio automático;
  - para trás, o personagem recua de costas, sem virar, mais devagar e sem correr, com a animação de andar ao contrário.
- **Travamento ao voltar do jogo para a seleção:** ao liberar a tela do jogo, o renderizador (`flutter_angle`) zerava a biblioteca EGL, que é compartilhada com a prévia da seleção. Agora o jogo recarrega essa biblioteca logo depois (`RenderViewerService`). Para isso, o `flutter_angle` passou a ser declarado diretamente no `pubspec.yaml`, na mesma versão que já vinha com o three_js.
- **Design:** a pasta `ui_ux` foi removida. Tudo de UI e UX está em `.claude/DESIGN.md`, que agora descreve também a tela VIP.
- **Cenários e carregamento** — As três artes fornecidas ambientam o carregamento, o acesso e a escolha do personagem. A barra dourada permanece cheia, com brilho em movimento e posição estável na troca de frases.

## Testes automatizados

A análise estática passou. O teste de troca de frases identificou um deslocamento da barra. Após a correção, os 102 testes passaram na execução completa no macOS com `flutter test --no-pub --concurrency=3`.

- `auth_vip_service_test`:
  - soma de meses no fim do mês;
  - conta nova sem VIP;
  - reativar a renovação sem mudar o fim do período;
  - primeira troca de apelido liberada;
  - toda skin tem uma alternativa grátis.
- `auth_account_repository_test`:
  - ativação, renovação automática e cancelamento com relógio controlado;
  - troca de apelido com VIP, apelido igual, formato inválido, bloqueio de 3 meses e o apelido antigo liberado.
- `vip_status_panel_widget_test`: os quatro estados do painel.
- `skin_select_card_widget_test`: cadeado e nome acessível.
- `character_skin_model_test`: a face existe em `assets` e nos artefatos.

## Como validar (stag)

1. Entrar com `menino@menino.com` / `menino` e conferir:
   - "Olá, Menino!" com o botão de editar;
   - sem botão VIP nem o nome SkooLand;
   - as faces novas nos cartões.
2. Entrar em SkooLand e conferir:
   - para trás recua de costas, sem virar e sem correr;
   - sem os botões de guia visual e de passeio.
3. Tocar em "Escolher personagem": deve voltar sem travar. Repetir duas ou três vezes.
4. Tocar no botão de editar (sem VIP):
   - abre a oferta;
   - "Assinar VIP" pede a confirmação do adulto;
   - confirmar mostra "Você é VIP", com os dias para renovar.
5. Voltar: aparece o selo VIP ao lado do apelido.
6. Tocar em editar e trocar o apelido (testar `Ana1` e `Menina` com erro, depois um válido):
   - a tela mostra a data da próxima troca;
   - voltar mostra "Olá, <novo apelido>!".
7. Tocar no selo VIP e em "Cancelar assinatura":
   - aparece "Termina em N dias";
   - "Voltar a renovar" desfaz.
8. Fechar e reabrir o app e conferir o VIP e o apelido mantidos.
