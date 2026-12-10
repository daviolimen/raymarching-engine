#import "slides-template.typ": (
  apresentacao,
  slide-capa,
  slide,
  card-destaque,
  card-simples,
  slide-screenshot-placeholder,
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
#let p1 = "[Integrante 1]"
#let p2 = "[Integrante 2]"
#let p3 = "[Integrante 3]"
#let p4 = "[Integrante 4]"

#show: apresentacao.with(
  titulo: "Engine de Raymarching em Tempo Real",
  disciplina: "PSI3572 — Computação Visual",
)

// =============================================================================
// SLIDE 1 — CAPA
// =============================================================================
#slide-capa(
  titulo: "Engine de Raymarching em Tempo Real",
  subtitulo: "Desenhando mundos 3D com raios de luz e funções de distância",
  instituicao: "Escola Politécnica da Universidade de São Paulo",
  disciplina: "PSI3572 — Computação Visual",
  autores: (
    (nome: p1, tema: "A Ideia & Visão Geral"),
    (nome: p2, tema: "SDFs & Sphere Tracing"),
    (nome: p3, tema: "Fusão Suave & Iluminação"),
    (nome: p4, tema: "Animação, FPS & Demo"),
  ),
  data: "2026",
)

// =============================================================================
// SLIDE 2 — ROTEIRO DA APRESENTAÇÃO
// =============================================================================
#slide(
  titulo: "Roteiro da Apresentação",
  subtitulo: "Como nossa engine transforma matemática simples em cenas 3D interativas (~10 min)",
)[
  #v(10pt)
  #grid(
    columns: (1fr, 1fr),
    rows: (1fr, 1fr),
    gutter: 16pt,
    card-simples(titulo: "Parte 1 · A Ideia Geral (" + p1 + ")", cor: cor-primaria)[
      - Como computadores normalmente desenham em 3D
      - Por que o _raymarching_ é uma abordagem diferente
      - Como CPU e placa de vídeo dividem o trabalho
    ],
    card-simples(titulo: "Parte 2 · Encontrando Objetos (" + p2 + ")", cor: cor-destaque)[
      - Um raio de luz para cada pixel da tela
      - O que é um mapa de distâncias (SDF)
      - Passo a passo visual do _sphere tracing_
    ],
    card-simples(titulo: "Parte 3 · Esculpindo e Iluminando (" + p3 + ")", cor: cor-alerta)[
      - Combinando formas simples como massinha (CSG)
      - Fusão orgânica estilo gotas de líquido (_smooth min_)
      - Luz, sombras suaves e profundidade nos cantos
    ],
    card-simples(titulo: "Parte 4 · Movimento, Velocidade e Demo (" + p4 + ")", cor: rgb("#2563EB"))[
      - Animações fluidas e pontes líquidas dinâmicas
      - O truque que dobrou a velocidade (2,1× mais FPS)
      - *Demonstração ao vivo* da engine em tempo real
    ],
  )
]

// =============================================================================
// PARTE 1 — A IDEIA (Integrante 1 · ~2,5 min)
// =============================================================================
#slide(
  titulo: "Como um Computador Desenha em 3D?",
  subtitulo: "Malhas de triângulos vs. descrever formas por uma regra de distância",
  parte: "1",
  apresentador: p1,
)[
  #align(center)[
    #image("figuras/triangulos_vs_sdf.svg", height: 6.4cm)
  ]
  #v(6pt)
  #card-destaque(titulo: "Por que isso importa?", cor: cor-destaque)[
    Em vez de guardar milhares de triângulos na memória, descrevemos cada objeto com *uma única regra matemática*. O resultado são curvas perfeitamente lisas e efeitos orgânicos muito naturais.
  ]
]

#slide(
  titulo: "A Ideia do Raymarching",
  subtitulo: "Uma analogia intuitiva para entender o algoritmo em 30 segundos",
  parte: "1",
  apresentador: p1,
)[
  #v(6pt)
  #card-destaque(titulo: "Imagine caminhar em uma sala escura...", cor: cor-primaria)[
    Você não vê onde estão os móveis, mas tem um sensor mágico que responde a uma única pergunta:
    *_"Qual é a distância até o objeto mais próximo de mim agora?"_*
  ]

  #v(14pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 14pt,
    card-simples(titulo: "1. Pergunta", cor: cor-primaria)[
      Se o sensor diz *"3 metros"*, você sabe com 100% de certeza que não há nada a menos de 3 metros em nenhuma direção.
    ],
    card-simples(titulo: "2. Avança com Segurança", cor: cor-destaque)[
      Você dá um passo de exatamente 3 metros para frente — *impossível bater em algo* nesse trajeto!
    ],
    card-simples(titulo: "3. Repete até Encostar", cor: cor-alerta)[
      Quando a distância ficar quase zero, você sabe que *encostou na superfície* — e descobriu o que está naquele pixel.
    ],
  )

  #v(14pt)
  #align(center)[
    #text(size: 11.5pt, weight: "semibold", fill: cor-primaria)[
      Nossa engine faz exatamente isso — para *todos os pixels da tela ao mesmo tempo*, dezenas de vezes por segundo.
    ]
  ]
]

#slide(
  titulo: "Por Dentro da Engine (Visão Geral)",
  subtitulo: "A CPU organiza a cena; a placa de vídeo (GPU) calcula todos os pixels em paralelo",
  parte: "1",
  apresentador: p1,
)[
  #v(4pt)
  #align(center)[
    #image("figuras/pipeline.svg", height: 6.0cm)
  ]
  #v(10pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 16pt,
    card-simples(titulo: "Papel da CPU (C++20 + ImGui)", cor: cor-primaria)[
      Controla a janela, o mouse (câmera orbital), o editor interativo de objetos e as animações.
    ],
    card-simples(titulo: "Papel da GPU (OpenGL + GLSL)", cor: cor-destaque)[
      Desenha apenas *1 triângulo* cobrindo a tela e executa o algoritmo de _raymarching_ em paralelo para cada pixel.
    ],
  )
]

// =============================================================================
// PARTE 2 — SDFs E SPHERE TRACING (Integrante 2 · ~2,5 min)
// =============================================================================
#slide(
  titulo: "Da Tela para o Mundo 3D",
  subtitulo: "Cada pixel da imagem funciona como uma janelinha por onde lançamos um raio",
  parte: "2",
  apresentador: p2,
)[
  #align(center)[
    #image("figuras/camera_coords.svg", height: 5.9cm)
  ]
  #v(4pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 14pt,
    card-destaque(titulo: "Câmera como um Olho", cor: cor-primaria)[
      A câmera fica no ponto `ro` e olha através de uma tela virtual. Cada pixel define uma direção única `rd`.
    ],
    card-destaque(titulo: "Caminhando em Linha Reta", cor: cor-alerta)[
      A posição ao longo do raio é apenas: *início + distância × direção*. Basta aumentar a distância até acertar algo.
    ],
  )
]

#slide(
  titulo: "O Mapa de Distâncias (SDF)",
  subtitulo: "Uma função que diz a distância até o objeto — e se estamos fora ou dentro dele",
  parte: "2",
  apresentador: p2,
)[
  #align(center)[
    #image("figuras/sdf_isolines.svg", height: 6.1cm)
  ]
  #v(6pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 12pt,
    card-simples(titulo: "Valor Positivo (+)", cor: cor-destaque)[
      Estamos *fora* do objeto. O número é o raio da área livre ao redor.
    ],
    card-simples(titulo: "Igual a Zero (0)", cor: cor-primaria)[
      Estamos *exatamente na superfície* — é aqui que desenhamos o pixel!
    ],
    card-simples(titulo: "Valor Negativo (−)", cor: rgb("#2563EB"))[
      Estamos *dentro* do objeto (útil para cortar e esculpir formas).
    ],
  )
]

#slide(
  titulo: "Passo a Passo: Sphere Tracing",
  subtitulo: "Saltos grandes no espaço vazio, passos cuidadosos perto da superfície",
  parte: "2",
  apresentador: p2,
)[
  #align(center)[
    #image("figuras/sphere_tracing.svg", height: 5.9cm)
  ]
  #v(6pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 14pt,
    card-destaque(titulo: "Rápido e Seguro", cor: cor-destaque)[
      Cada círculo tracejado é uma *zona garantidamente vazia*. O raio nunca atravessa um objeto por acidente.
    ],
    card-destaque(titulo: "Quando o Raio Para?", cor: cor-alerta)[
      Quando chega muito perto da superfície (*acerto*) ou quando vai longe demais sem tocar nada (*céu*).
    ],
  )
]

// =============================================================================
// PARTE 3 — ESCULPINDO, FUNDINDO E ILUMINANDO (Integrante 3 · ~2,5 min)
// =============================================================================
#slide(
  titulo: "Formas Simples que Viram Cenas Complexas",
  subtitulo: "Oito blocos básicos combinados com operações de escultura (CSG)",
  parte: "3",
  apresentador: p3,
)[
  #align(center)[
    #image("figuras/csg_primitivas.svg", height: 6.4cm)
  ]
  #v(6pt)
  #card-destaque(titulo: "Tudo com Operações Simples", cor: cor-primaria)[
    Com mapas de distância, *juntar* dois objetos é apenas pegar a menor distância (`min`), e *furar* um objeto com outro é inverter o sinal da distância. Tudo é editável em tempo real pela interface.
  ]
]

#slide(
  titulo: "Fusão Orgânica: Smooth Minimum",
  subtitulo: "Transformando junções rígidas em transições fluidas como gotas de líquido",
  parte: "3",
  apresentador: p3,
)[
  #align(center)[
    #image("figuras/smooth_min.svg", height: 6.0cm)
  ]
  #v(6pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 14pt,
    card-destaque(titulo: "Geometria Fluida", cor: cor-coral)[
      Um único controle de suavidade `k` cria uma "ponte" contínua entre objetos próximos — sem reconstruir malhas.
    ],
    card-destaque(titulo: "Mistura Suave de Cores", cor: cor-destaque)[
      Na região de fusão, as cores dos dois objetos se misturam gradualmente, deixando o efeito natural e orgânico.
    ],
  )
]

#slide(
  titulo: "Luz, Sombras Suaves e Profundidade",
  subtitulo: "O mesmo mapa de distâncias também calcula iluminação realista",
  parte: "3",
  apresentador: p3,
)[
  #align(center)[
    #image("figuras/iluminacao.svg", height: 6.1cm)
  ]
  #v(6pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 10pt,
    card-simples(titulo: "Luz & Brilho", cor: cor-primaria)[
      Superfícies viradas para o Sol ficam claras; o brilho especular cria reflexos realistas.
    ],
    card-simples(titulo: "Sombras Suaves", cor: cor-alerta)[
      Um raio até o Sol mede quão perto passou de obstáculos, criando penumbras macias.
    ],
    card-simples(titulo: "Cantos Escuros (AO)", cor: cor-destaque)[
      5 checagens curtas detectam cantos e contato com o chão, dando sensação de peso.
    ],
  )
]

// =============================================================================
// PARTE 4 — MOVIMENTO, DESEMPENHO E DEMO (Integrante 4 · ~3 min)
// =============================================================================
#slide(
  titulo: "Dando Vida à Cena: Animações",
  subtitulo: "Trajetórias suaves que fazem os objetos se fundirem e separarem em movimento",
  parte: "4",
  apresentador: p4,
)[
  #v(4pt)
  #align(center)[
    #image("figuras/animacoes.svg", height: 6.1cm)
  ]
  #v(10pt)
  #card-destaque(titulo: "Movimento + Smooth Minimum = Efeito Líquido", cor: rgb("#2563EB"))[
    A CPU atualiza apenas a posição e rotação de cada objeto a cada quadro. Quando duas formas animadas se aproximam, a ponte líquida do _smooth min_ surge automaticamente — e se rompe quando elas se afastam!
  ]
]

#slide(
  titulo: "Fazendo Rodar em Tempo Real",
  subtitulo: "Como dobramos a fluidez da engine sem mudar a imagem final",
  parte: "4",
  apresentador: p4,
)[
  #v(2pt)
  #align(center)[
    #image("figuras/desempenho_culling.svg", height: 5.9cm)
  ]
  #v(8pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 14pt,
    card-destaque(titulo: "2,1× Mais Rápido com Culling", cor: cor-destaque)[
      Cada objeto ganha uma *esfera protetora*. Se o raio está longe dela, nem calculamos a forma detalhada — pulamos direto!
    ],
    card-destaque(titulo: "Escala de Resolução", cor: rgb("#2563EB"))[
      Para máquinas mais simples, a interface permite ajustar a resolução interna em tempo real, chegando a quase *100 FPS*.
    ],
  )
]

#slide(
  titulo: "Demonstração ao Vivo",
  subtitulo: "Explorando a engine interativa em tempo real (./build/raymarcher)",
  parte: "4",
  apresentador: p4,
)[
  #v(6pt)
  #grid(
    columns: (1.25fr, 1fr),
    gutter: 18pt,
    [
      #card-simples(titulo: "Roteiro da Demonstração (~1,5 min)", cor: rgb("#2563EB"))[
        #v(4pt)
        1. *Preset Galeria:* girar a câmera e mostrar as 8 formas, sombras suaves e contato com o chão.
        2. *Preset Fusão:* ajustar o controle `k` ao vivo para ver objetos se fundindo e recortando.
        3. *Preset Dança:* mostrar as animações criando e rompendo pontes líquidas em tempo real.
        4. *Modos de Depuração:* alternar para *Normais* e *Heatmap de Passos* (mostrando onde o raio trabalha mais).
      ]
    ],
    [
      #card-destaque(titulo: "Atalhos Úteis na Hora", cor: cor-destaque)[
        - *Mouse (arrastar):* girar a câmera
        - *Roda do mouse:* zoom
        - *Espaço:* pausar / retomar animação
        - *Tecla H:* esconder / mostrar a interface
        - *Tecla R:* recarregar _shaders_ ao vivo
      ]
      #v(10pt)
      #align(center)[
        #box(fill: rgb("#EFF6FF"), stroke: 1pt + rgb("#93C5FD"), radius: 6pt, inset: 10pt, width: 100%)[
          #text(size: 10pt, weight: "semibold", fill: cor-primaria)[
            Próximo slide: capturas de backup caso precisemos mostrar sem executar ao vivo.
          ]
        ]
      ]
    ],
  )
]

#slide(
  titulo: "Resultados Visuais da Engine",
  subtitulo: "Espaço para capturas de tela (backup da demonstração ao vivo)",
  parte: "4",
  apresentador: p4,
)[
  #v(4pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 14pt,
    slide-screenshot-placeholder(
      titulo: "Preset Galeria",
      descricao: "As 8 primitivas com iluminação completa, sombras suaves e AO.",
      dica: "#image(\"figuras/galeria.png\")",
      altura: 8.6cm,
    ),
    slide-screenshot-placeholder(
      titulo: "Presets Fusão & Dança",
      descricao: "Fusão suave (smin), mistura de cores e animações líquidas.",
      dica: "#image(\"figuras/fusao.png\")",
      altura: 8.6cm,
    ),
    slide-screenshot-placeholder(
      titulo: "Debug: Heatmap & Normais",
      descricao: "Visualização do custo por pixel e das normais da superfície.",
      dica: "#image(\"figuras/heatmap.png\")",
      altura: 8.6cm,
    ),
  )
]

// =============================================================================
// SLIDE 16 — CONCLUSÃO E PERGUNTAS
// =============================================================================
#slide(
  titulo: "Conclusão",
  subtitulo: "O que aprendemos construindo uma engine gráfica do zero",
)[
  #v(8pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 14pt,
    card-simples(titulo: "Matemática Visual", cor: cor-primaria)[
      Regras simples de distância substituem milhares de triângulos e tornam curvas e fusões totalmente naturais.
    ],
    card-simples(titulo: "Poder da GPU", cor: cor-destaque)[
      Rodar o algoritmo em paralelo para cada pixel permite iluminação, sombras suaves e edição interativa em tempo real.
    ],
    card-simples(titulo: "Otimização Prática", cor: cor-alerta)[
      Ideias intuitivas como o _culling_ por esfera envolvente dobraram o desempenho (2,1×) mantendo a qualidade visual.
    ],
  )

  #v(1.1cm)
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
