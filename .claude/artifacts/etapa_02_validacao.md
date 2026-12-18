# Etapa 02 — Guia visual e interface básica

- **Estado:** APPROVED
- **Base:** commit `246e781` + alterações locais não commitadas
- **Plataforma de teste:** macOS
- **Flutter:** 3.50.3 (FVM)

## Como executar

```
fvm flutter run -d macos --dart-define-from-file=envs/stag.json
```

O botão do guia visual só aparece no ambiente **stag**.

## O que foi entregue

- **Componentes:** `material_ui` 1.14.0 adicionado como dependência direta, substituindo o `package:flutter/material.dart` descontinuado.
- **Tipografia:** Nunito, fonte variável embutida em `assets/fonts/` com a licença OFL. Pesos 600 a 800 definidos pelo eixo `wght`. Registrada em `catalogo_assets.md`.
- **Design system em `lib/core/theme/`:**
  - Cores: sol (principal), lagoa (secundária), coral, céu, grama, lilás, tinta (texto e contornos) e creme (superfícies).
  - Escala de espaçamentos, cantos arredondados, contorno de 2,5, profundidade dos botões, área mínima de toque de 56 pontos e duração das animações.
  - Escala tipográfica: título, subtítulo, texto, rótulo e legenda.
  - Componentes: botão com ícone e rótulo (principal, secundário, neutro e desabilitado), botão redondo de ícone e painel translúcido. Todos com contorno escuro e sombra sólida, no mesmo traço dos objetos 3D.
- **Interface sobre a cena 3D:**
  - Botão **Andar/Correr** no canto inferior direito. Por enquanto só troca o estado visual; a movimentação vem na etapa 04.
  - Botão de paleta no canto superior direito, que abre o **Guia visual do SkooLand** com cores, tipografia, botões e escala sobre a cena.
- **Acessibilidade:** rótulos para leitores de tela nos botões, dica (tooltip) nos botões de ícone e contraste WCAG verificado por testes. Com a redução de movimento ativada, o painel abre sem animação.
- **Logs:** `world_hud_pace_changed`, `style_guide_opened`, `style_guide_closed` e `style_guide_sample_pressed`.

## Testes automatizados

- `fvm dart format lib test`: nenhuma alteração pendente.
- `fvm flutter analyze`: nenhum problema.
- `fvm flutter test`: 20 testes passaram. Os novos cobrem o contraste dos pares de cor do tema (mínimo de 4,5:1 para texto comum e 3:1 para texto grande no desabilitado), as cores das variantes de botão, o hexadecimal das amostras e o toque, o estado desabilitado e o rótulo de acessibilidade do botão.

Os testes automatizados não aprovam a etapa.

## Roteiro de validação manual

1. Abrir o app e conferir o botão **Andar** (amarelo) no canto inferior direito, sobre a cena.
2. Tocar no botão e conferir a troca para **Correr** (verde-azulado), depois voltar.
3. Abrir o guia pelo botão de paleta no canto superior direito.
4. Avaliar a paleta diante da cena: harmonia com o céu, a grama e os objetos, e destaque dos botões.
5. Avaliar a tipografia Nunito: leitura, pesos e tamanhos.
6. Avaliar os botões: tamanho para toque, contorno, sombra, resposta ao toque e estado desabilitado.
7. Conferir o contraste dos textos sobre o painel translúcido.
8. Fechar o guia e confirmar que a câmera da cena continua funcionando.
9. Ativar *Reduzir movimento* no macOS e confirmar que o painel abre sem animação.

## Limitações conhecidas

- Os botões Andar/Correr ainda não movem o avatar; a movimentação pertence às etapas 04 a 06.
- Os textos da interface estão em pt-BR em arquivos de configuração. Ainda não há internacionalização.
- A iluminação da cena aprovada na etapa 01 foi mantida sem alterações.

## Feedback e correções

1. **O personagem ainda não anda.** É esperado: a movimentação pertence às etapas 04 a 06, e o botão Andar/Correr só troca o estado visual.
2. **Manter paleta e design system consistentes.** A interface e a cena tinham paletas separadas, com tons parecidos, mas diferentes. Foi criada uma paleta única em `lib/core/theme/configs/theme_palette_config.dart`, da qual derivam `ThemeColorsConfig` (interface) e `WorldPaletteConfig` (cena). Os tons compartilhados são tinta (textos e contornos), céu, grama, sol (botão principal, flores amarelas e copas douradas), coral, lilás, creme e lagoa (botão secundário, postes e, no tom claro, a camisa do avatar). A cor de grama da interface passou a ser a da cena. A cena da etapa 01 mudou levemente nas flores, nas copas douradas, nos postes e nos olhos do avatar, com autorização do usuário. Três testes garantem que os tons continuem iguais. Validado pelo usuário.

## Aprovação

Aprovada pelo usuário em 2026-12-17.
