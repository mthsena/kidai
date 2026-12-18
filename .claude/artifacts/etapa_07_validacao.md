# Etapa 07 — Catálogo de skins gratuitas: 5 meninos

- **Estado:** APPROVED (2026-12-18)
- **Base:** commit `ecf0358`, com o trabalho desta etapa ainda sem commit
- **Plataforma de teste:** macOS

## Como executar

```
fvm flutter run -d macos --dart-define-from-file=envs/stag.json
```

Na clareira, abra a prévia do personagem pelo botão no topo e troque a skin na lista: Menino 1 a Menino 5 e Menina 1.

## O que foi entregue

- **Quatro meninos novos**, gerados no Tripo a partir das imagens de referência (uma geração cada):
  - `boy_02`: esportivo, amarelo.
  - `boy_03`: despojado, xadrez vermelho.
  - `boy_04`: gamer, moletom roxo.
  - `boy_05`: aventureiro, jaqueta verde-oliva.
- **Animações padronizadas:** todos os meninos usam os mesmos 8 clipes do Mixamo. A tabela com termo de busca e posição está no catálogo de skins.
- **Novo fluxo de animação:**
  - Só a skin de referência (`boy_01`, e `girl_01` para as meninas) guarda os 8 clipes baixados do Mixamo.
  - As outras baixam só o `idle` com a malha.
  - O script copia as outras 7 animações da referência e ajusta o pulo pela altura de cada personagem.
  - No teste com o `boy_02`, a cópia ficou praticamente igual aos clipes do Mixamo.
- **Passada medida** para os pés não deslizarem:

  | Skin | Andar (m) | Correr (m) |
  | --- | --- | --- |
  | `boy_02` | 1,31 | 2,09 |
  | `boy_03` | 1,30 | 2,08 |
  | `boy_04` | 1,39 | 2,21 |
  | `boy_05` | 1,16 | 1,85 |

- **Orçamento:** de 10,3 mil a 11 mil triângulos, 65 ossos e GLB de cerca de 2,7 MB por skin. As seis skins são pré-carregadas no carregamento inicial.

## O que validar

1. **Fidelidade:** comparar cada menino com a imagem dele em `.claude/artifacts/characters/`. Conferir rosto, cabelo, roupa e cores.
2. **Diversidade:** os cinco juntos devem ter estilos, cores, tons de pele e cabelos diferentes.
3. **Animações em cada menino:** tocar repouso, andar, correr, pular, acenar, dançar, sim e não.
   - Ver se mãos ou braços atravessam o corpo ou a roupa, principalmente no dançar e no acenar.
   - Ver se o cabelo e as golas deformam bem.
4. **Pés:** andando e correndo, os pés não devem deslizar no chão.
5. **Zoom máximo:** girar cada skin e olhar ombros, cotovelos, punhos, joelhos e pés.

Se algum clipe ficar ruim num menino, baixe só esse clipe no Mixamo para ele, em `resources/mixamo/characters/<sexo>/<número>/`. O arquivo próprio passa a valer no lugar da cópia.

## Fora desta etapa

- O avatar da clareira continua sendo o `boy_01`. A escolha de skin pelo jogador entra numa etapa futura.
- As meninas novas são a etapa 08. O conjunto padrão de animações femininas ainda vai ser definido.
