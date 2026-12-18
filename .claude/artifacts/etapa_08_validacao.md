# Etapa 08 — Catálogo de skins gratuitas: 5 meninas

- **Estado:** BLOCKED, incompleta, aguardando créditos do Tripo
- **Base:** commit `6127f34`, com o trabalho desta etapa ainda sem commit
- **Plataforma de teste:** macOS

## Como executar

```
fvm flutter run -d macos --dart-define-from-file=envs/stag.json
```

Na clareira, abra a prévia do personagem pelo botão no topo e escolha Menina 2 na lista.

## Situação

| Skin | Estilo | Situação |
| --- | --- | --- |
| `girl_01` | casual, coral e creme | pronta (etapa 03) |
| `girl_02` | artística, lilás | APPROVED (2026-12-18) |
| `girl_03` | esportiva, azul-céu | imagem pronta, aguardando créditos do Tripo |
| `girl_04` | urbana, rosa | imagem pronta, aguardando créditos do Tripo |
| `girl_05` | estudiosa, azul-marinho | imagem pronta, aguardando créditos do Tripo |

## O que foi entregue até agora

- **`girl_02`**:
  - Gerada no Tripo numa tentativa só. Tem 10.146 triângulos e 65 ossos.
  - O `idle` foi baixado do Mixamo. É o mesmo clipe da `girl_01`.
  - As outras 7 animações foram copiadas da `girl_01`, que é a referência das meninas.
  - Passada medida: andar 1,28 m e correr 1,69 m.
- **ZIP do Mixamo:** agora fica em `resources/mixamo/characters/<sexo>/<número>/upload.zip`, junto das animações.

## O que validar agora

1. **Fidelidade:** comparar a Menina 2 com `.claude/artifacts/characters/girl/02.png`. Conferir rosto, cabelo, roupa e cores.
2. **Animações:** tocar as 8 e ver se mãos ou braços atravessam o corpo, a jardineira ou o cabelo.
3. **Pés:** andando e correndo, os pés não devem deslizar.

## Pendências para fechar a etapa

- Créditos do Tripo para gerar `girl_03`, `girl_04` e `girl_05`.
- Conjunto padrão de animações das meninas (termo de busca, linha e coluna). Se mudar algum clipe da `girl_01`, ela baixa esse clipe de novo, e as outras são remontadas.
