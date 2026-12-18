# Etapa 03 — Pipeline de skins e primeiras skins (menino e menina)

- **Estado:** APPROVED (2026-12-17)
- **Base:** commit `ed999e2`, com o trabalho desta etapa ainda sem commit
- **Plataforma de teste:** macOS
- **Ferramentas:** Flutter 3.50.3 (FVM), Blender 4.5 LTS (linha de comando), MCP `tripo`, Mixamo (navegador)

## Como executar

```
fvm flutter run -d macos --dart-define-from-file=envs/stag.json
```

A prévia abre pelo botão de boneco no canto superior direito, que só aparece no ambiente **stag**.

## O que foi entregue

- **Mudança de rumo aprovada pelo responsável:** os personagens agora são skins completas e predefinidas, geradas no Tripo a partir de uma imagem. Os corpos-base customizáveis feitos por script saíram do projeto (BUSINESS §3 e §4.2).
- **Duas skins finais**, as duas com aparência de 12 anos:

  | Skin | Arquivo | Malha | Tamanho |
  | --- | --- | --- | --- |
  | `boy_01` | `assets/characters/skins/boy_01.glb` | 10,5 mil triângulos | 2,7 MB |
  | `girl_01` | `assets/characters/skins/girl_01.glb` | 11,2 mil triângulos | 2,4 MB |

  - Textura 2048 px em JPEG embutida no GLB, com material único `skin`.
  - Esqueleto Mixamo de 65 ossos, com dedos.
  - 8 animações: `idle`, `walk`, `run`, `jump`, `wave`, `dance`, `yes` e `no`.
- **Pipeline:**
  - Etapas: imagem de referência → Tripo (pelo MCP, P2.0 Smart, 5 mil quads) → ZIP para o Mixamo → esqueleto e animações no Mixamo → `scripts/art/build_skin.py` → GLB.
  - Arquivos de projeto em `resources/characters/` e arquivos do app em `assets/characters/skins/`.
- **O que o script faz:**
  - Detecta a orientação do modelo e ajusta escala e pivô nos pés.
  - Junta as 8 animações num único GLB.
  - Mantém andar, correr e pular no lugar e descarta transformações de objeto gravadas nas animações.
  - Limpa dados órfãos antes de salvar.
- **App:**
  - A prévia lista as skins e aplica a textura do modelo com sombreamento suave (`MeshStandardMaterial`).
  - Os botões na lateral trocam a animação com transição de 0,25 s. As animações contínuas repetem, e os gestos tocam uma vez e param na pose final.
- **Catálogo:** `.claude/artifacts/catalogo_skins.md` traz o prompt-base, um estilo e uma cor dominante diferentes para cada uma das 10 skins, e o fluxo de geração.

## Comparações feitas

| Item | Opções testadas | Escolha |
| --- | --- | --- |
| Modelo do Tripo | H3.5 com máximo de polígonos (1,6 milhão de triângulos, refeito por script) e P2.0 Smart (10 mil) | P2.0 Smart: mais leve e com textura limpa |
| Animações | Presets e esqueleto do Tripo, e Mixamo | Mixamo: movimento mais natural e o "não" já pronto |
| Envio ao Mixamo | FBX exportado pelo Blender e OBJ em ZIP | ZIP: o FBX é recusado com "unable to map existing skeleton" |

## Testes

- `fvm dart format lib test`: ok.
- `fvm flutter analyze`: nenhum problema.
- `fvm flutter test`: 26 testes passaram. Os testes conferem que toda skin aponta para um GLB existente, que o id segue o catálogo e que o GLB tem só o material `skin`, com textura e esqueleto.
- Revisão por render no Blender: frente, rosto, três quartos, e um quadro de cada animação nas duas skins. Os pés ficam no chão, o rosto gira inteiro com a cabeça, e o cabelo e a roupa acompanham o corpo.

## Roteiro de validação manual

1. Abra a prévia e escolha **Menino 1**. Gire a câmera em volta e aproxime do rosto, das mãos e dos tênis.
2. Toque em cada animação: Parado, Andar, Correr, Pular, Acenar, Dançar, Sim e Não. Confira se as transições são suaves, se os pés apoiam no chão e se nada atravessa o corpo.
3. Repita com **Menina 1**.
4. Compare cada uma com a imagem de referência em `.claude/artifacts/skins/`.

## Skills usadas

`rigging`, `export-pipeline` e `texture-workflow`. A skill `rigging` sugere nomes de osso como `L_arm_upper`, mas a BUSINESS exige o padrão Mixamo, então vale a BUSINESS.

## Limitações

- A luz da prévia foi ajustada para o toon e ainda não foi calibrada para a textura das skins. Pode ficar um pouco escura ou clara.
- As animações da menina vêm de clipes do Mixamo diferentes dos do menino (outro idle, outro pulo, outra dança).
- O "completar com IA" do Tripo não existe como opção no MCP.
- Falta confirmar se o plano do Tripo permite uso comercial; está pendente no catálogo de assets.
- As 8 skins restantes do catálogo serão produzidas nas etapas 07 e 08.

## Feedback e correções

- Aprovada pelo responsável em 2026-12-17, depois de testar as duas skins animadas no app.
- Pedidos atendidos durante a etapa: idade fixa de 12 anos, catálogo com estilos e cores variados, skins gratuitas padrão sem acessórios, pasta `resources/` para os arquivos de projeto e uma versão final por skin.
