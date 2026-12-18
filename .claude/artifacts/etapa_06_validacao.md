# Etapa 06 — Movimentação em 360° e validação da área piloto

- **Estado:** APPROVED (2026-12-17)
- **Base:** commit `cb835c4`, com o trabalho desta etapa e o polimento de câmera e movimento ainda sem commit
- **Plataforma de teste:** macOS (referência até a etapa 35)

## Como executar

```
fvm flutter run -d macos --dart-define-from-file=envs/stag.json
```

Para medir desempenho, rodar em modo profile e ler o painel na tela (em profile, o log não imprime):

```
fvm flutter run -d macos --profile --dart-define-from-file=envs/stag.json
```

## O que foi entregue

- **Polimento estilo World of Warcraft (pedido durante a etapa):**
  - No chão, o avatar acelera e para em cerca de 0,1 s; o embalo longo vale só no pulo.
  - Para trás (S ou direcional para baixo), o avatar dá meia-volta em cerca de 0,17 s e anda na nova direção, sem girar a câmera.
  - Enquanto você segura e arrasta, a câmera fica onde você a deixar. Ao soltar, ela volta suavemente (cerca de 0,4 s) para trás do personagem, com a inclinação padrão, e o zoom é mantido.
  - A câmera não tem inércia: para de girar assim que você solta. Ela mira à altura dos ombros e gira de forma mais responsiva.
- **Passeio automático** (botão de rota no topo, só no stag):
  - Leva o avatar a um ponto livre da clareira e percorre as oito direções numa volta andando e noutra correndo.
  - Depois faz curvas contínuas andando e correndo, com paradas no meio.
  - Qualquer comando seu cancela o passeio. Ao terminar, grava no log o resumo de desempenho.
- **Painel de desempenho** (botão de velocímetro no topo, só no stag):
  - Mostra FPS, tempo de quadro (médio, 95% e pior), chamadas de desenho, triângulos, geometrias e texturas.
  - O FPS fica verde dentro da meta e coral fora dela.
  - O resumo também vai para o log a cada 5 s, mas só em debug.
- **BUSINESS:** §3.1 recebeu a meia-volta e a volta da câmera ao soltar; §8 recebeu as ferramentas de medição e a meta de menos de 100 chamadas de desenho.

## Verificações executadas

- `fvm flutter analyze`: sem problemas.
- `fvm flutter test`: 63 testes passando, entre eles:
  - passeio: oito direções, andar e correr, sem sair da área;
  - medição: FPS, 95% e pior quadro, janela recente e pausas ignoradas;
  - meia-volta.
- Linha de base em **debug**, no macOS, janela de 800×600, avatar parado:

  | Métrica | Valor |
  | --- | --- |
  | FPS | ~100 |
  | Quadro médio | ~10 ms |
  | Quadro 95% | 14 ms (meta: 16,7 ms) |
  | Chamadas de desenho | 413 |
  | Triângulos | 314 mil |

## Pontos de atenção

- **413 chamadas de desenho e 314 mil triângulos por quadro:** a meta é menos de 100 chamadas. O peso vem dos 437 objetos do cenário provisório, cada um com contorno e sombra. No Mac não pesa; em celulares de entrada vai pesar. A proposta é juntar a geometria estática (merge e instancing) na etapa 14, junto com os modelos definitivos da cidade.
- **Medição em profile:** fica com você, pelo painel na tela, durante o passeio.

## Roteiro de validação manual

1. Andar com W, girar com A e D e dar meia-volta com S: conferir resposta imediata e meia-volta sem girar a câmera.
2. Segurar e arrastar a câmera para ver o rosto; soltar e conferir a volta suave para trás do personagem.
3. Testar curvas, diagonais (W + A/D) e trocas de ritmo (Shift e botão correr).
4. Ligar o painel de desempenho e iniciar o passeio automático. Em profile, anotar FPS e quadro 95% parado, andando, correndo e em curva.
5. Comparar a clareira com as três referências e anotar abaixo:

   | Referência | Como avaliar | Avaliação do responsável |
   | --- | --- | --- |
   | PK XD | Distinguir o avatar, a roupa e os pontos de encontro à distância normal de jogo | |
   | Pokémon Violet | Percorrer trilhas, girar a câmera e reconhecer caminhos entre árvores e áreas abertas | |
   | Pokémon Legends Z-A | Acompanhar o avatar ao virar e se mover integrado ao ambiente (as fachadas e a cidade chegam nas etapas 14 e 15) | |

## Feedback

- 2026-12-17: aprovada pelo responsável. Comparação com as referências: a área piloto ficou boa; refinar depois com artes melhores (modelos definitivos do cenário nas etapas 14 e 15).

- Durante a etapa:
  - meia-volta rápida para trás;
  - câmera que volta à posição padrão ao soltar;
  - movimento e câmera mais próximos do World of Warcraft.
