# Etapa 03 — Corpos-base menino e menina no Blender

- **Estado:** AWAITING_VALIDATION
- **Base:** commit `fbca0bb`
- **Plataforma de teste:** macOS
- **Flutter:** 3.50.3 (FVM) · **Blender:** 4.5 LTS (linha de comando e MCP `blender-mcp`)

## Como executar

```
fvm flutter run -d macos --dart-define-from-file=envs/stag.json
```

A prévia abre pelo botão de boneco no canto superior direito, que só aparece no ambiente **stag**.

Para gerar os modelos de novo:

```
blender --background --factory-startup --python scripts/art/build_kid_characters.py
```

## O que foi entregue

- **Dois corpos-base**, menino e menina, gerados pelo script `scripts/art/build_kid_characters.py`:
  - `assets/characters/kid_male.glb` e `assets/characters/kid_female.glb`.
  - Fontes em `assets/characters/blender/` e texturas de rosto em `assets/characters/textures/`.
- **Estilo:** cartoon toon para pré-adolescentes de 9 a 15 anos, seguindo as referências de menino e menina em `.claude/artifacts/`. Cerca de 5 cabeças de altura e 1,55 m.
- **Rosto:**
  - Olhos 3D com globo, íris, pupila, dois brilhos, pálpebra em arco e linha de cílios. A menina tem cílios mais marcados.
  - Nariz arredondado e orelhas modelados.
  - Sobrancelhas, sorriso, bochechas e sardas (no menino) numa textura com transparência sobre a pele, para que o tom de pele continue customizável.
- **Cabelo:**
  - Menino: mechas que saem do redemoinho, com topete de lado.
  - Menina: chanel com franja de lado e pontas viradas para fora.
- **Mãos e pés:**
  - Mãos com cinco dedos.
  - Tênis com sola, biqueira, língua, gola acolchoada, cadarço e faixa lateral.
- **Roupa base:**
  - Menino: camiseta com gola, barra, mangas com acabamento e estrela, mais calça jeans com barra dobrada.
  - Menina: camiseta com acabamentos coral e estrela pequena, shorts com barra, meias coral com faixa.
  - Roupas, penteados e acessórios virão como peças de customização sobre esses corpos.
- **Esqueleto:** raiz, quadril, coluna em três partes, pescoço, cabeça, clavículas, braços, antebraços, mãos, dedos com duas falanges, coxas, canelas, pés e dedos dos pés.
- **Tamanho dos arquivos:** cerca de 37 mil triângulos (menino) e 40 mil (menina), com contorno.
- **No app:** cada material vira toon com a cor da paleta em `CharacterPaletteConfig`. O rosto usa a textura embutida no GLB.
- **Tela de prévia (stag):** céu, disco de grama e a mesma luz da praça. Arrastar gira, a rolagem aproxima e os botões **Masculino**/**Feminino** trocam o corpo.
- **Render compartilhado:** luz, materiais toon, contorno e câmera orbital estão em `lib/core/render/`, usados pela praça e pela prévia.
- **Logs:** `character_preview_opened`, `character_preview_ready`, `character_preview_body_changed` e `character_preview_closed`.

## Testes automatizados

- `fvm dart format lib test`: nenhuma alteração pendente.
- `fvm flutter analyze`: nenhum problema.
- `fvm flutter test`: 30 testes passaram. Eles cobrem:
  - Os nomes de material e a existência dos GLB.
  - Que todo material exportado no GLB tem slot no app.
  - A diferença de pele, cabelo e roupa entre os corpos.
  - O contorno igual ao da cena e a tinta branca do rosto.

Os testes automatizados não aprovam a etapa.

## Roteiro de validação manual

1. Abrir a prévia pelo botão de boneco.
2. Avaliar o menino de perto e de longe:
   - Proporções e idade aparente (9 a 15 anos).
   - Rosto, olhos, cabelo, mãos e tênis.
3. Girar ao redor e conferir costas, lados e contorno.
4. Tocar em **Feminino** e repetir.
5. Comparar os dois com as referências em `.claude/artifacts/`.
6. Voltar pela seta e confirmar que a praça segue igual.

## Limitações conhecidas

- **Arte:** os modelos são gerados por código e ficam abaixo do nível de um artista 3D. Isso vale principalmente para o cabelo e para as dobras de roupa.
- **Pose e animação:** os corpos ficam em pose de repouso, sem animação.
- **Desempenho:** o tamanho é alto para muitos jogadores na tela. Versões mais leves ficam para a etapa de multiplayer.
- **Praça:** o avatar da praça continua o placeholder até a etapa de movimentação.

## Feedback e correções

1. **Arte melhor seguindo as referências.** Os modelos foram refeitos com rosto expressivo, cabelo em mechas e roupa detalhada.
2. **Girl.blend como referência.** Aproveitada só a técnica: malha mais leve, rosto em textura e esqueleto completo. O estilo segue as imagens.
3. **Público de 9 a 15 anos.** Saíram as proporções chibi e o visual de primeira infância. Os personagens agora têm cerca de 5 cabeças, pescoço, membros longos e roupas atuais.
4. **Novas referências de menino e menina.** As proporções e o estilo foram aproximados das imagens. A etapa entrega dois corpos-base com roupa simples; a customização vem depois.
5. **Detalhes essenciais.** Mãos com dedos, olhos 3D, tênis detalhados, nariz, orelhas e cabelo em mechas.
