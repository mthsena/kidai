# Etapa 01 — Cena local 3D em Flutter e three_js

- **Estado:** APPROVED
- **Base:** commit `ae36eb6` + alterações locais não commitadas
- **Plataforma de teste:** macOS
- **Flutter:** 3.50.3 (FVM)

## Como executar

```
fvm flutter run -d macos --dart-define-from-file=envs/stag.json
```

Ou, no VS Code, a configuração **SkooLand (stag)**.

## O que foi entregue

- Cena 3D local, sem rede, renderizada pelo three_js dentro do Flutter.
- Clareira circular com gramado, caminho em anel, lago central com pedras na margem, árvores redondas, rosadas, douradas e pinheiros, arbustos, canteiros de flores, dois bancos e dois postes.
- Avatar provisório feito de formas simples, só para avaliar escala, volume e enquadramento. O modelo definitivo vem do Blender na etapa 03.
- Toon shading com três faixas de luz, luz hemisférica suave, sol com sombras projetadas e névoa leve no horizonte.
- Câmera em terceira pessoa centrada no avatar: arrastar gira e inclina, a rolagem aproxima e afasta. A inclinação é limitada para não passar abaixo do chão, e o deslocamento lateral fica desligado.
- Com a redução de movimento do sistema ativada, a inércia da câmera é desligada.
- Log `world_scene_ready` com a quantidade de objetos, malhas e materiais e o tempo de montagem. Em caso de falha, o log é `world_scene_setup_failed`.

## Testes automatizados

- `fvm dart format lib test`: nenhuma alteração pendente.
- `fvm flutter analyze`: nenhum problema.
- `fvm flutter test`: 11 testes passaram. Eles cobrem a distribuição dos objetos (determinismo, limites do terreno, caminho e lago livres, corredor de visão da câmera, bancos virados para o centro), as faixas do toon shading e as peças dos objetos.

Os testes automatizados não aprovam a etapa.

## Roteiro de validação manual

1. Abrir o app com a rede desligada e confirmar que a cena aparece.
2. Na abertura, avaliar o enquadramento: avatar de costas para a câmera, lago e praça à frente.
3. Comparar com a seção 4 da business e com as referências em `.claude/artifacts/`: cores vivas e harmoniosas, volumes arredondados, faixas de luz e sombra legíveis, sombras de contato sob árvores, bancos e avatar.
4. Arrastar para girar ao redor do avatar e inclinar a câmera. Confirmar que a câmera não atravessa o chão.
5. Usar a rolagem para aproximar e afastar. Conferir a leitura da cena no zoom mínimo e no máximo.
6. Redimensionar a janela e confirmar que a cena se ajusta.
7. Ativar *Reduzir movimento* no macOS, reabrir o app e confirmar que a câmera para sem inércia.
8. Observar a fluidez ao girar. O FPS medido no macOS serve só como referência até a etapa 35.

## Limitações conhecidas

- Avatar e objetos são provisórios, feitos de formas simples. Ainda não há movimentação, que pertence às etapas 04 a 06.
- As cores e as intensidades de luz não foram conferidas visualmente pelo agente. Os ajustes ficam centralizados em `lib/game/world/configs/`.
- Ainda não há colisão nem câmera desviando de árvores, que pertencem à etapa 16.
- A interface usa só a camada `widgets` do Flutter. O `package:flutter/material.dart` foi descontinuado no Flutter 3.50 em favor do `material_ui`, e essa decisão fica para a etapa 02.

## Feedback e correções

1. **Luz muito alta.** Foram reduzidas a luz hemisférica, de 1,6 para 0,9, e o sol, de 2,6 para 1,5, em `WorldSceneConfig`. As faixas do toon shading foram mantidas.

2. **Luz ainda alta.** Causa encontrada: no three_js 0.3.1, a conversão de cores fica desligada (`ColorManagement.legacyMode = true`), então as cores em hexadecimal entram sem conversão, mas o visualizador convertia a saída para sRGB. A conversão aplicada só na saída clareava e desbotava toda a cena. A saída passou para espaço linear (`colorSpace: ColorSpace.linear` em `WorldSceneService.settings`), e as cores na tela agora correspondem às da paleta. As intensidades da correção 1 foram mantidas.

3. **Imagem ruim (captura de tela).** Problemas observados e correções:
   - **Superexposição:** gramado bege, caminho, pedras e lago quase brancos. O port soma as luzes sem dividir por π. A luz hemisférica caiu de 0,9 para 0,55 e o sol, de 1,5 para 0,6.
   - **Manchas quadriculadas nas copas e arbustos:** falhas de sombra projetada pelo próprio objeto. Os objetos agora só projetam sombra, e só o chão recebe. O `bias` passou de -0,0005 para -0,0008 e o `normalBias`, de 0,02 para 0,04.
   - **Silhuetas fracas:** foram adicionados contornos escuros (casco invertido) em todas as peças, para dar silhuetas claras como nas referências.
   - **Formas facetadas:** as esferas passaram de 20x14 para 32x20 segmentos, e cilindros e cones, de 14 para 20.
   - **Arbusto bloqueando a câmera:** o corredor de visão atrás do avatar agora vale para todos os objetos, exceto as pedras do lago.
   - **Faixa "DEBUG":** removida (`debugShowCheckedModeBanner: false`).

   Validado pelo usuário: luz, cores e enquadramento ficaram bons.

4. **Arte ainda fraca.** Os objetos e o avatar feitos de formas simples não atingem a qualidade das referências. Isso é esperado nesta etapa e fica para os modelos feitos no Blender (etapa 03 para personagens, etapa 14 para a cidade).

## Aprovação

Aprovada pelo usuário em 2026-12-17, com a ressalva do item 4.
