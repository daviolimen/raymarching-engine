#import "slides-template.typ": (
  apresentacao,
  slide-capa,
  slide,
  card-destaque,
  card-simples,
  cor-primaria,
  cor-destaque,
  cor-alerta,
  cor-coral,
  cor-suave,
  cor-texto,
)

// =============================================================================
// CONFIGURAÇÃO DO GRUPO (edite os 4 nomes uma única vez aqui!)
// =============================================================================
#let p1 = "Jake Werner"
#let p2 = "Michael Senna Chiarelli"
#let p3 = "Eduardo Rodrigues Leal"
#let p4 = "Davi de Oliveira"

#show: apresentacao.with(
  titulo: "Engine de Raymarching em Tempo Real",
  disciplina: "PSI3572 — Computação Visual",
)

// =============================================================================
// SLIDE 1 — CAPA (já mostra a divisão dos 4 integrantes!)
// =============================================================================
#slide-capa(
  titulo: "Engine de Raymarching em Tempo Real",
  subtitulo: "Desenhando mundos 3D com raios de luz e funções de distância",
  instituicao: "Escola Politécnica da Universidade de São Paulo",
  disciplina: "PSI3572 — Computação Visual",
  autores: (
    (nome: p1, tema: "Ideia Geral & Arquitetura"),
    (nome: p2, tema: "SDFs & Sphere Tracing"),
    (nome: p3, tema: "Fusão Suave & Iluminação"),
    (nome: p4, tema: "Animação, FPS & Demo"),
  ),
  data: "2026",
)

// =============================================================================
// PARTE 1 — A IDEIA GERAL (Integrante 1 · Slides 1–4 · ~2 min)
// =============================================================================
#slide(
  titulo: "Como um Computador Desenha em 3D?",
  subtitulo: "Malhas de triângulos vs. funções de distância (SDF)",
  parte: "1",
  apresentador: p1,
)[
  #v(4pt)
  #align(center)[
    #image("figuras/triangulos_vs_sdf.svg", height: 6.3cm)
  ]
  #v(10pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 12pt,
    card-simples(titulo: "Matemática simples", cor: cor-primaria)[
      1 fórmula por forma — sem armazenar malhas.
    ],
    card-simples(titulo: "Fácil de combinar", cor: cor-destaque)[
      Fundir e recortar objetos com 1 linha de código.
    ],
    card-simples(titulo: "Paralelo na GPU", cor: cor-alerta)[
      Cada pixel calcula seu próprio raio de forma independente.
    ],
  )
]

#slide(
  titulo: "A Ideia do Raymarching",
  subtitulo: "Analogia: caminhar em uma sala escura com um sensor de distância",
  parte: "1",
  apresentador: p1,
)[
  #v(10pt)
  #card-destaque(titulo: "Única informação do sensor:", cor: cor-primaria)[
    #align(center)[
      #text(size: 14pt, weight: "bold", fill: cor-primaria)[
        _"Qual é a distância até o objeto mais próximo?"_
      ]
    ]
  ]

  #v(18pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 16pt,
    card-simples(titulo: "1. Mede", cor: cor-primaria)[
      Sensor diz *"3 metros"* → espaço garantidamente livre.
    ],
    card-simples(titulo: "2. Avança", cor: cor-destaque)[
      Passo seguro de *3 metros* → impossível bater em algo.
    ],
    card-simples(titulo: "3. Repete", cor: cor-alerta)[
      Distância *≈ 0* → encostou na superfície!
    ],
  )

  #v(20pt)
  #align(center)[
    #text(size: 12pt, weight: "semibold", fill: cor-destaque)[
      A GPU faz isso para *todos os pixels ao mesmo tempo*, dezenas de vezes por segundo.
    ]
  ]
]

#slide(
  titulo: "Por Dentro da Engine",
  subtitulo: "Divisão de trabalho entre CPU e GPU",
  parte: "1",
  apresentador: p1,
)[
  #v(6pt)
  #align(center)[
    #image("figuras/pipeline.svg", height: 6.4cm)
  ]
  #v(10pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 16pt,
    card-simples(titulo: "CPU · C++20 + ImGui", cor: cor-primaria)[
      Janela · câmera (mouse) · editor da cena · animações
    ],
    card-simples(titulo: "GPU · OpenGL + GLSL", cor: cor-destaque)[
      _Raymarching_ em paralelo para cada pixel da tela
    ],
  )
]

// =============================================================================
// PARTE 2 — SDFs E SPHERE TRACING (Integrante 2 · Slides 5–7 · ~2,5 min)
// =============================================================================
#slide(
  titulo: "Da Tela para o Mundo 3D",
  subtitulo: "Cada pixel da imagem lança um raio",
  parte: "2",
  apresentador: p2,
)[
  #align(center)[
    #image("figuras/camera_coords.svg", height: 6.6cm)
  ]
  #v(6pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 14pt,
    card-destaque(titulo: "Câmera → Pixel", cor: cor-primaria)[
      Origem na câmera (`ro`) · direção única por pixel (`rd`).
    ],
    card-destaque(titulo: "Raio em linha reta", cor: cor-alerta)[
      `p(t) = ro + t · rd` — avançamos `t` até atingir a cena.
    ],
  )
]

#slide(
  titulo: "O Mapa de Distâncias (SDF)",
  subtitulo: "Um único número diz quão perto estamos — e de que lado",
  parte: "2",
  apresentador: p2,
)[
  #align(center)[
    #image("figuras/sdf_isolines.svg", height: 6.5cm)
  ]
  #v(6pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 12pt,
    card-simples(titulo: "Positivo (+)", cor: cor-destaque)[
      *Fora* do objeto · raio livre seguro.
    ],
    card-simples(titulo: "Zero (0)", cor: cor-primaria)[
      *Na superfície* · ponto visível.
    ],
    card-simples(titulo: "Negativo (−)", cor: rgb("#2563EB"))[
      *Dentro* do objeto · usado para recortes.
    ],
  )
]

#slide(
  titulo: "Passo a Passo: Sphere Tracing",
  subtitulo: "Saltos grandes no vazio, passos curtos perto da superfície",
  parte: "2",
  apresentador: p2,
)[
  #align(center)[
    #image("figuras/sphere_tracing.svg", height: 6.6cm)
  ]
  #v(6pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 14pt,
    card-destaque(titulo: "Esferas seguras", cor: cor-destaque)[
      Cada círculo é livre de colisões — o raio nunca atravessa um objeto.
    ],
    card-destaque(titulo: "Critério de parada", cor: cor-alerta)[
      Distância `< ε` (*acerto*) · distância máxima (*céu*).
    ],
  )
]

// =============================================================================
// PARTE 3 — ESCULPINDO, FUNDINDO E ILUMINANDO (Integrante 3 · Slides 8–10 · ~2,5 min)
// =============================================================================
#slide(
  titulo: "Formas Simples que Viram Cenas Complexas",
  subtitulo: "8 primitivas básicas + operações de escultura (CSG)",
  parte: "3",
  apresentador: p3,
)[
  #align(center)[
    #image("figuras/csg_primitivas.svg", height: 6.7cm)
  ]
  #v(6pt)
  #card-destaque(titulo: "Escultura por matemática simples", cor: cor-primaria)[
    *União* = `min` · *Subtração* = inverter o sinal · *Interseção* = `max` — tudo editável em tempo real.
  ]
]

#slide(
  titulo: "Fusão Orgânica: Smooth Minimum",
  subtitulo: "De junções rígidas a transições fluidas estilo gotas de líquido",
  parte: "3",
  apresentador: p3,
)[
  #align(center)[
    #image("figuras/smooth_min.svg", height: 6.5cm)
  ]
  #v(6pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 14pt,
    card-destaque(titulo: "Ponte suave (k)", cor: cor-coral)[
      Um único parâmetro `k` suaviza o encontro entre objetos próximos.
    ],
    card-destaque(titulo: "Mistura de cores", cor: cor-destaque)[
      As tonalidades se fundem gradualmente na transição.
    ],
  )
]

#slide(
  titulo: "Luz, Sombras Suaves e Profundidade",
  subtitulo: "A mesma SDF calcula iluminação, penumbra e oclusão ambiente",
  parte: "3",
  apresentador: p3,
)[
  #align(center)[
    #image("figuras/iluminacao.svg", height: 6.4cm)
  ]
  #v(6pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 10pt,
    card-simples(titulo: "Luz & Brilho", cor: cor-primaria)[
      Lambert (difusa) + Blinn-Phong (especular).
    ],
    card-simples(titulo: "Sombras Suaves", cor: cor-alerta)[
      Raio até a luz estima penumbra pela folga `h / t`.
    ],
    card-simples(titulo: "Oclusão (AO)", cor: cor-destaque)[
      5 checagens curtas escurecem cantos e contatos.
    ],
  )
]

// =============================================================================
// PARTE 4 — MOVIMENTO, DESEMPENHO E DEMO (Integrante 4 · Slides 11–13 + demo ao vivo · ~3,5 min)
// =============================================================================
#slide(
  titulo: "Dando Vida à Cena: Animações",
  subtitulo: "Trajetórias suaves atualizadas na CPU a cada quadro",
  parte: "4",
  apresentador: p4,
)[
  #v(4pt)
  #align(center)[
    #image("figuras/animacoes.svg", height: 6.4cm)
  ]
  #v(10pt)
  #card-destaque(titulo: "Movimento + Smooth Minimum", cor: rgb("#2563EB"))[
    Quando formas animadas se aproximam, a ponte líquida surge automaticamente — e se rompe ao se afastarem.
  ]
]

#slide(
  titulo: "Fazendo Rodar em Tempo Real",
  subtitulo: "2,1× mais velocidade sem perda de qualidade visual",
  parte: "4",
  apresentador: p4,
)[
  #v(2pt)
  #align(center)[
    #image("figuras/desempenho_culling.svg", height: 6.3cm)
  ]
  #v(8pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 14pt,
    card-destaque(titulo: "Culling por Esfera (2,1×)", cor: cor-destaque)[
      Raio longe da esfera envolvente? Pula o cálculo do objeto!
    ],
    card-destaque(titulo: "Escala de Resolução", cor: rgb("#2563EB"))[
      Ajuste em tempo real na interface — até ~100 FPS.
    ],
  )
]

#let captura(arquivo, legenda) = [
  #box(clip: true, radius: 6pt, stroke: 0.8pt + rgb("#CBD5E1"))[
    #image("figuras/" + arquivo, width: 100%)
  ]
  #v(-4pt)
  #align(center)[#text(size: 9pt, weight: "semibold", fill: cor-texto)[#legenda]]
]

#slide(
  titulo: "O que a Engine Consegue Fazer",
  subtitulo: "Capturas reais da engine — a seguir, demonstração ao vivo",
  parte: "4",
  apresentador: p4,
)[
  #v(2pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 12pt,
    row-gutter: 6pt,
    captura("cap_galeria.png", "8 primitivas · sombras suaves · AO"),
    captura("cap_fusao.png", "União suave + recorte (smin / smax)"),
    captura("cap_danca.png", "Pontes líquidas em movimento"),
    captura("cap_sombras.png", "Sol baixo: penumbra pela folga h/t"),
    captura("cap_normais.png", "Depuração: normais (∇f)"),
    captura("cap_heatmap.png", "Depuração: heatmap de passos"),
  )
]

// =============================================================================
// SLIDE 14 — CONCLUSÃO E PERGUNTAS
// =============================================================================
#slide(
  titulo: "Conclusão",
  subtitulo: "Principais aprendizados do projeto",
)[
  #v(10pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 14pt,
    card-simples(titulo: "Matemática Visual", cor: cor-primaria)[
      Regras simples de distância permitem fusões e recortes naturais.
    ],
    card-simples(titulo: "Paralelismo na GPU", cor: cor-destaque)[
      Um raio por pixel viabiliza sombras suaves e edição em tempo real.
    ],
    card-simples(titulo: "Otimização Prática", cor: cor-alerta)[
      _Culling_ por esfera dobrou o desempenho (2,1×) mantendo a imagem.
    ],
  )

  #v(1.2cm)
  #block(
    width: 100%,
    fill: cor-primaria,
    radius: 10pt,
    inset: (x: 24pt, y: 18pt),
  )[
    #grid(
      columns: (1fr, auto),
      align: (left + horizon, right + horizon),
      [
        #text(size: 20pt, weight: "bold", fill: white)[Obrigado pela atenção!]
        #linebreak()
        #text(size: 11.5pt, fill: rgb("#CBD5E1"))[Ficamos à disposição para perguntas e testes na engine.]
      ],
      [
        #text(size: 10pt, weight: "semibold", fill: rgb("#99F6E4"))[#p1 · #p2]
        #linebreak()
        #text(size: 10pt, weight: "semibold", fill: rgb("#99F6E4"))[#p3 · #p4]
        #linebreak()
        #text(size: 9pt, fill: rgb("#CBD5E1"))[PSI3572 — Computação Visual · 2026]
      ],
    )
  ]
]
