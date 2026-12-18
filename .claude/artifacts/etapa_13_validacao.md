# Etapa 13 — Benchmark de personagens (roteiro de validação)

Feita só com as skins que já têm modelo (boy 01–04 e girl 02). Gerar modelos e objetos novos fica para quando houver créditos do Tripo.

## Como rodar
- `fvm flutter run -d macos --profile --dart-define-from-file=envs/stag.json` (medir em profile ou release).
- No mapa, abrir o menu e ligar o painel de desempenho.
- No mesmo menu, tocar em "Personagens de teste": alterna 0 → 5 → 10 → 20 → 0.

## O que conferir
- Os extras aparecem em anéis em volta do ponto de partida: uns andam, outros correm em círculo, outros dançam ou ficam parados.
- O painel mostra "Personagens extras" e "Memória do app" (RSS) junto de FPS, tempo de quadro, chamadas de desenho, triângulos, geometrias e texturas.
- O log tem `world_benchmark characters= spawn_ms=` a cada troca e `world_performance ... characters= rss_mb=` a cada 5 s.

## Metas
| Extras | Meta |
|---|---|
| 10 | 60 FPS no J7 Neo e no iPhone 6s; ≥ 30 FPS nos intermediários; < 100 chamadas de desenho |
| 20 | sem travamento perceptível |

## Anotar
| Aparelho | Extras | FPS | 95% (ms) | Pior (ms) | Chamadas | Memória (MB) | spawn_ms |
|---|---|---|---|---|---|---|---|
| macOS | 0 | | | | | | |
| macOS | 5 | | | | | | |
| macOS | 10 | | | | | | |
| macOS | 20 | | | | | | |

Se não bater a meta, propor otimizações (texturas 1024, LOD, animação pausada fora da câmera, menos ossos) antes de aplicar.
