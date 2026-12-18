# Catálogo de skins grátis

Regras na seção 3 da business. Fluxo de produção na seção 4.2. Todas as skins deste catálogo são grátis (as skins VIP entram na etapa 11) e têm aparência de 12 anos.

O nome da skin no jogo é o nome genérico do seu estilo (coluna Estilo), mostrado no cartão da tela Escolha seu personagem. A face de cada skin é fornecida pelo responsável e fica em `.claude/artifacts/characters/<sexo>/<número>_face.png`, com cópia em `assets/characters/<sexo>/<número>_face.png`.

Cada skin tem um estilo e uma cor dominante próprios. Juntas, as 10 cobrem a roda de cores e vários gostos, sempre com aparência de 12 anos. As skins gratuitas são padrão: só roupa simples do dia a dia, sem acessórios (óculos, fones, bonés, faixas, bijuterias, mochilas). Acessórios e extras ficam para as skins pagas, no futuro.

| Skin | Estilo | Cor dominante | Pele | Cabelo | Roupa | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| `boy_01` | casual | verde-azulado | branca, clara | castanho ondulado com topete | camiseta verde-azulada com estrela, jeans dobrado, tênis coral | pronta, animada, no app |
| `boy_02` | esportivo | amarelo | negra retinta | crespo curto, degradê nas laterais e volume no topo | jaqueta esportiva amarela com listras brancas sobre camiseta branca, bermuda preta, tênis cano alto branco e amarelo | pronta, animada, no app |
| `boy_03` | despojado | vermelho | parda | cacheado médio, cachos soltos | camisa xadrez vermelha aberta sobre camiseta cinza, calça bege larga, tênis preto | pronta, animada, no app |
| `boy_04` | gamer | roxo | morena, oliva | liso preto curto com franja lateral | moletom roxo com um pequeno coração pixelado, calça jogger preta, tênis roxo e branco | pronta, animada, no app |
| `boy_05` | aventureiro | verde-oliva | morena acobreada, traços indígenas brasileiros | liso preto até o queixo | jaqueta leve verde-oliva aberta sobre camiseta laranja, bermuda cáqui, tênis marrom | pronta, animada, no app |
| `girl_01` | casual | coral e creme | morena | castanho ondulado em chanel com franja de lado | camiseta creme com estrela coral, shorts grafite dobrado, meias coral, tênis | pronta, animada, no app |
| `girl_02` | artística | lilás | negra retinta | crespo volumoso (black power) | jardineira jeans curta sobre camiseta lilás, tênis branco | pronta, animada, no app |
| `girl_03` | esportiva | azul-céu | branca com sardas | ruivo liso em rabo de cavalo alto | jaqueta esportiva azul-céu, shorts de corrida azul-marinho, meias brancas, tênis de corrida branco e azul | imagem pronta, aguardando créditos do Tripo |
| `girl_04` | urbana | rosa | parda | cacheado longo e solto | moletom rosa largo, calça jeans clara de perna larga, tênis branco robusto | imagem pronta, aguardando créditos do Tripo |
| `girl_05` | estudiosa | azul-marinho | clara, traços asiáticos (descendência japonesa) | preto liso longo com franja reta | cardigã azul-marinho sobre camisa polo branca, saia-short plissada azul-marinho, tênis branco | imagem pronta, aguardando créditos do Tripo |

## Prompt-base da imagem de referência

O prompt-base descreve o estilo das imagens aprovadas de `boy_01` e `girl_01` (`.claude/artifacts/characters/`). Para criar uma skin nova, copie o prompt-base e troque só os três campos entre colchetes, usando a tabela abaixo. O resto não muda, para todas as skins ficarem com o mesmo visual. O prompt fica em inglês porque os geradores de imagem respondem melhor assim.

Para ficar ainda mais parecido, anexe ao gerador a imagem `boy/01.png` (meninos) ou `girl/01.png` (meninas) como **referência de estilo**, se ele aceitar imagem de referência. Use-a só para o estilo, nunca para copiar rosto, cabelo ou roupa.

```
Stylized 3D animated-movie character render, same art style as a modern family animated feature film:
soft rounded shapes, smooth slightly glossy skin with subtle subsurface glow, rosy cheeks,
large expressive brown-toned eyes with big round irises and a bright catchlight, thick well-defined eyebrows,
small rounded nose, gentle closed-mouth smile, hair sculpted in big soft glossy clumps with clear strands.
Character: a 12-year-old [boy/girl], [APPEARANCE].
Outfit: [OUTFIT]. Simple casual clothes with matte cotton and denim textures, clean seams,
contrasting trims, at most one small simple print, no logos, no text.
No accessories: no glasses, headphones, hats, caps, headbands, hair clips, jewelry, watches, bags or backpacks.
Full body, single character, front view only, centered. Standing straight facing the camera in a symmetrical
A-pose: arms relaxed and slightly away from the body (about 30 degrees), palms facing the legs, fingers relaxed
and slightly apart, legs straight, feet slightly apart, toes forward. Eyes looking at the camera.
Preteen proportions, about 5.5 heads tall, long slim limbs, visible neck, natural 12-year-old body.
Hair does not cover the eyes, hands or shoulders.
Entire body visible from the top of the hair to the soles of the shoes, with margin around.
Plain light gray background (#E5E5E5), soft even front studio lighting, no cast shadow, no floor, no props.
High resolution, clean textures, clean silhouette.
```

Campos:

- `[boy/girl]`: `boy` ou `girl`.
- `[APPEARANCE]`: tom de pele, traços, cabelo (tipo, cor e penteado) e cor dos olhos.
- `[OUTFIT]`: roupa de cima, de baixo, meias e calçado, com cores.

Antes de enviar a imagem, conferir: um personagem só, de frente, corpo inteiro com margem, sem sombra no chão, mãos visíveis e afastadas do corpo.

Aparência e roupa em inglês, por skin:

| Skin | [APPEARANCE] | [OUTFIT] |
| --- | --- | --- |
| `boy_01` | fair skin, wavy chestnut-brown hair with a soft swept-up quiff, brown eyes | a teal t-shirt with a small cream star on the chest and cream trims on the collar and sleeves, straight blue jeans with rolled cuffs, coral sneakers with white soles and white laces |
| `boy_02` | dark brown skin, short black coily hair with a fade on the sides and volume on top, dark brown eyes | a yellow sporty zip track jacket with white side stripes over a white t-shirt, black athletic shorts to the knees, white and yellow high-top basketball sneakers |
| `boy_03` | light brown (mixed-race) skin, medium-length loose dark brown curly hair, brown eyes | an open red plaid flannel overshirt over a plain gray t-shirt, loose beige pants, black sneakers with white soles |
| `boy_04` | olive tan skin, short straight black hair with a side-swept fringe, dark eyes | a purple hoodie with a small pixel-art heart patch on the chest, black jogger pants, purple and white sneakers |
| `boy_05` | warm copper-brown skin with Indigenous Brazilian features, straight black hair to the chin, dark eyes | an open lightweight olive-green jacket over a plain orange t-shirt, khaki shorts to the knees, brown sneakers |
| `girl_01` | warm medium-brown skin, wavy brown bob haircut with a side-swept fringe, brown eyes | a cream t-shirt with a small coral star and coral trims on the collar and sleeves, charcoal shorts with rolled hems, coral ankle socks, coral and white sneakers |
| `girl_02` | dark brown skin, big voluminous black afro hair, dark brown eyes | short denim overalls over a plain lilac t-shirt, white sneakers |
| `girl_03` | fair skin with light freckles, straight red hair in a high ponytail, green eyes | a sky-blue zip track jacket, navy running shorts, white ankle socks, white and sky-blue running sneakers |
| `girl_04` | light brown (mixed-race) skin, long loose dark brown curly hair, brown eyes | an oversized soft pink hoodie, light-wash wide-leg jeans, chunky white sneakers |
| `girl_05` | light skin with East Asian (Japanese Brazilian) features, long straight black hair with straight bangs, dark eyes | a navy cardigan over a white polo shirt, a plain navy pleated skort, white sneakers |

## Geração e animação

1. O responsável gera a imagem com o prompt-base e salva em `.claude/artifacts/characters/<sexo>/<número>.png`.
2. O agente gera o modelo no Tripo pelo MCP `tripo` com as configurações fixas da seção 4.2 da business: imagem para 3D, modelo P2.0, uma geração, malha Smart com topologia quad nova e 5.000 polígonos, completar com IA, textura 2K com iluminação e PBR.
3. O agente gera o ZIP para o Mixamo em `resources/mixamo/characters/<sexo>/<número>/upload.zip`.
4. O responsável sobe o ZIP no Mixamo, marca os pontos e baixa só o `idle` (Breathing Idle) com a malha em `resources/mixamo/characters/<sexo>/<número>/`. A skin de referência de cada sexo (`boy_01` nos meninos e `girl_01` nas meninas) tem as 8 animações baixadas. Na pasta do Mixamo, só as referências guardam as 8. As outras skins guardam só o `idle`. O script copia as outras 7 da referência. Um clipe que der interseção naquele personagem é baixado no Mixamo só para ele.
5. O agente monta `assets/characters/<sexo>/<número>.glb`.

## Animações padrão do Mixamo

Todas as skins gratuitas do mesmo sexo usam os mesmos clipes. A skin de referência tem todos baixados. As demais baixam só o `idle`, e o script copia o resto. A posição conta a partir do canto superior esquerdo do resultado da busca. Conferir também o nome do clipe, porque a ordem dos resultados pode mudar.

| Animação | Termo de busca | Meninos: linha, coluna | Meninos: clipe | Meninas: linha, coluna | Meninas: clipe |
| --- | --- | --- | --- | --- | --- |
| `idle` | breathing idle | 1, 1 | Breathing Idle | a definir | a definir |
| `walk` | walk | 3, 2 | Walking | a definir | a definir |
| `run` | run | 3, 2 | Running | a definir | a definir |
| `jump` | jump | 3, 1 | Jump | a definir | a definir |
| `wave` | wave | 1, 4 | Waving | a definir | a definir |
| `dance` | dance | 7, 2 | House Dancing | a definir | a definir |
| `yes` | yes | 1, 1 | Head Nod Yes | a definir | a definir |
| `no` | no | 1, 2 | Shaking Head No | a definir | a definir |

Opções de download: FBX Binary, With Skin, 30 FPS, sem redução de keyframes, In Place em `walk` e `run`.
