// =============================================================================
// Template de Apresentação 16:9 (Typst) — Mesmo estilo visual do relatório
// Projeto: Engine de Raymarching em Tempo Real — PSI3572
// =============================================================================

#let cor-primaria   = rgb("#1B365D") // Azul-marinho acadêmico
#let cor-destaque   = rgb("#0F766E") // Verde-petróleo
#let cor-alerta     = rgb("#D97706") // Âmbar
#let cor-coral      = rgb("#E11D48") // Coral (acentos visuais)
#let cor-texto      = rgb("#1E293B") // Grafite escuro
#let cor-suave      = rgb("#64748B") // Cinza médio
#let cor-fundo-card = rgb("#F8FAFC") // Fundo leve
#let cor-borda      = rgb("#CBD5E1") // Borda sutil

// Cores sutis por parte/apresentador (4 integrantes)
#let cores-parte = (
  "1": rgb("#1B365D"),
  "2": rgb("#0F766E"),
  "3": rgb("#B45309"),
  "4": rgb("#2563EB"),
)

// Estado global para metadados no rodapé
#let deck-titulo = state("deck-titulo", "Engine de Raymarching em Tempo Real")
#let deck-disciplina = state("deck-disciplina", "PSI3572 — Computação Visual")

// -----------------------------------------------------------------------------
// Configuração global do deck (16:9 widescreen)
// -----------------------------------------------------------------------------
#let apresentacao(
  titulo: "Engine de Raymarching em Tempo Real",
  disciplina: "PSI3572 — Computação Visual",
  corpo,
) = {
  set document(title: titulo)
  set text(
    lang: "pt",
    region: "BR",
    font: ("Inter", "Liberation Sans"),
    size: 13pt,
    fill: cor-texto,
  )
  set par(leading: 0.65em, spacing: 0.7em, justify: false)

  set page(
    width: 25.4cm,
    height: 14.2875cm, // 16:9 exato
    margin: 0pt,
    fill: white,
  )

  show raw.where(block: false): it => box(
    fill: rgb("#F1F5F9"),
    inset: (x: 4pt, y: 1.5pt),
    outset: (y: 1.5pt),
    radius: 3pt,
  )[
    #text(font: ("JetBrainsMono NF", "DejaVu Sans Mono"), size: 10.5pt, fill: cor-primaria)[#it]
  ]

  deck-titulo.update(titulo)
  deck-disciplina.update(disciplina)

  corpo
}

// -----------------------------------------------------------------------------
// Slide de Capa
// -----------------------------------------------------------------------------
#let slide-capa(
  titulo: "Engine de Raymarching em Tempo Real",
  subtitulo: "Desenhando mundos 3D com raios de luz e funções de distância",
  instituicao: "Escola Politécnica da Universidade de São Paulo",
  disciplina: "PSI3572 — Computação Visual",
  autores: (),
  data: "2026",
) = {
  page(margin: 0pt, fill: white)[
    // Faixa lateral esquerda decorativa
    #place(top + left)[
      #rect(width: 1.1cm, height: 100%, fill: cor-primaria)
    ]
    #place(top + left, dx: 1.1cm)[
      #rect(width: 0.18cm, height: 100%, fill: cor-destaque)
    ]

    // Conteúdo principal
    #pad(left: 2.3cm, right: 1.8cm, top: 1.4cm, bottom: 1.1cm)[
      #text(size: 10.5pt, weight: "semibold", tracking: 0.08em, fill: cor-destaque)[
        #upper(instituicao)
      ]
      #v(2pt)
      #text(size: 11.5pt, fill: cor-suave)[#disciplina]

      #v(1.3cm)

      #text(size: 32pt, weight: "bold", fill: cor-primaria, tracking: -0.02em)[
        #par(leading: 0.35em)[#titulo]
      ]
      #v(8pt)
      #text(size: 15.5pt, fill: cor-suave)[#subtitulo]

      #v(14pt)
      #line(length: 5cm, stroke: 3pt + cor-destaque)

      #v(1.1cm)

      // 4 integrantes em grade 2x2 ou 4 colunas
      #text(size: 9pt, weight: "bold", tracking: 0.08em, fill: cor-suave)[GRUPO · 4 INTEGRANTES]
      #v(8pt)
      #grid(
        columns: (1fr, 1fr, 1fr, 1fr),
        gutter: 12pt,
        ..autores.enumerate().map(((i, a)) => {
          let cor = cores-parte.at(str(i + 1), default: cor-primaria)
          block(
            width: 100%,
            fill: cor-fundo-card,
            stroke: (top: 2.5pt + cor, rest: 0.6pt + cor-borda),
            radius: 5pt,
            inset: (x: 10pt, y: 8pt),
          )[
            #text(size: 8pt, weight: "bold", fill: cor)[PARTE #(i + 1)]
            #linebreak()
            #v(2pt)
            #text(size: 10.5pt, weight: "semibold", fill: cor-texto)[#a.nome]
            #if "tema" in a [
              #linebreak()
              #text(size: 8.5pt, fill: cor-suave)[#a.tema]
            ]
          ]
        })
      )

      #v(1fr)
      #grid(
        columns: (1fr, auto),
        align: (left, right),
        text(size: 9.5pt, fill: cor-suave)[C++20 · OpenGL 3.3 · GLSL · Tempo Real],
        text(size: 10pt, weight: "semibold", fill: cor-primaria)[São Paulo, #data],
      )
    ]
  ]
}

// -----------------------------------------------------------------------------
// Slide Padrão de Conteúdo
// -----------------------------------------------------------------------------
#let slide(
  titulo: "",
  subtitulo: none,
  parte: none,       // "1", "2", "3", "4" ou none
  apresentador: none,
  corpo,
) = {
  page(margin: 0pt, fill: white)[
    // Barra superior fina
    #let cor-accent = if parte != none { cores-parte.at(parte, default: cor-primaria) } else { cor-primaria }
    #rect(width: 100%, height: 0.16cm, fill: cor-accent)

    #pad(left: 1.3cm, right: 1.3cm, top: 0.75cm, bottom: 0.75cm)[
      // Cabeçalho do slide
      #grid(
        columns: (1fr, auto),
        align: (left + horizon, right + horizon),
        [
          #text(size: 20pt, weight: "bold", fill: cor-primaria, tracking: -0.015em)[#titulo]
          #if subtitulo != none [
            #linebreak()
            #text(size: 11pt, fill: cor-suave)[#subtitulo]
          ]
        ],
        [
          #if parte != none and apresentador != none [
            #box(
              fill: cor-accent.lighten(90%),
              stroke: 0.8pt + cor-accent.lighten(45%),
              radius: 99pt,
              inset: (x: 11pt, y: 5pt),
            )[
              #text(size: 8.8pt, weight: "bold", fill: cor-accent)[Parte #parte · #apresentador]
            ]
          ] else if parte != none [
            #box(
              fill: cor-accent.lighten(90%),
              stroke: 0.8pt + cor-accent.lighten(45%),
              radius: 99pt,
              inset: (x: 11pt, y: 5pt),
            )[
              #text(size: 8.8pt, weight: "bold", fill: cor-accent)[Parte #parte]
            ]
          ]
        ],
      )

      #v(4pt)
      #line(length: 100%, stroke: 0.8pt + cor-borda)
      #v(8pt)

      // Corpo do slide
      #corpo
    ]

    // Rodapé fixo na base do slide com barra de progresso sutil
    #place(bottom + left, dx: 1.3cm, dy: -0.35cm)[
      #box(width: 22.8cm)[
        #context {
          let atual = counter(page).get().first()
          let total = counter(page).final().first()
          let frac = if total > 0 { atual / total } else { 1.0 }

          grid(
            columns: (1fr, auto),
            align: (left + horizon, right + horizon),
            [
              #text(size: 8.5pt, fill: cor-suave)[#deck-disciplina.get() · #deck-titulo.get()]
            ],
            [
              #text(size: 8.8pt, weight: "semibold", fill: cor-primaria)[#atual / #total]
            ],
          )
          v(3pt)
          box(width: 100%, height: 2.5pt, fill: rgb("#E2E8F0"), radius: 2pt)[
            #rect(width: frac * 100%, height: 2.5pt, fill: cor-accent, radius: 2pt)
          ]
        }
      ]
    ]
  ]
}

// -----------------------------------------------------------------------------
// Componentes visuais para slides
// -----------------------------------------------------------------------------

/// Cartão de destaque / intuição (baixo texto, alto impacto visual)
#let card-destaque(titulo: none, cor: cor-destaque, corpo) = {
  block(
    width: 100%,
    fill: cor.lighten(93%),
    stroke: (left: 3.5pt + cor, rest: 0.6pt + cor.lighten(60%)),
    radius: (right: 6pt, left: 0pt),
    inset: (x: 11pt, y: 7.5pt),
  )[
    #if titulo != none [
      #text(size: 10pt, weight: "bold", fill: cor)[#titulo]
      #v(2pt)
    ]
    #set text(size: 10.4pt, fill: cor-texto)
    #corpo
  ]
}

/// Cartão neutro para colunas/comparações
#let card-simples(titulo: none, cor: cor-primaria, corpo) = {
  block(
    width: 100%,
    fill: cor-fundo-card,
    stroke: (top: 2.5pt + cor, rest: 0.6pt + cor-borda),
    radius: 6pt,
    inset: (x: 11pt, y: 8pt),
  )[
    #if titulo != none [
      #text(size: 10.8pt, weight: "bold", fill: cor)[#titulo]
      #v(3pt)
    ]
    #set text(size: 10.3pt, fill: cor-texto)
    #corpo
  ]
}

/// Espaço reservado elegante para capturas de tela da engine nos slides
#let slide-screenshot-placeholder(
  titulo: "Captura de Tela",
  descricao: "Substitua por #image(\"...\")",
  dica: none,
  altura: 6.2cm,
) = {
  block(
    width: 100%,
    height: altura,
    fill: rgb("#F8FAFC"),
    stroke: (paint: cor-borda, thickness: 1.3pt, dash: "dashed"),
    radius: 8pt,
    inset: 12pt,
  )[
    #align(center + horizon)[
      #box(fill: rgb("#E2E8F0"), radius: 4pt, inset: (x: 8pt, y: 3pt))[
        #text(size: 8pt, weight: "bold", fill: cor-primaria)[CAPTURA DA ENGINE]
      ]
      #v(6pt)
      #text(size: 11.5pt, weight: "semibold", fill: cor-texto)[#titulo]
      #v(3pt)
      #text(size: 9.5pt, fill: cor-suave)[#descricao]
      #if dica != none [
        #v(5pt)
        #text(font: "JetBrainsMono NF", size: 8pt, fill: cor-destaque)[#dica]
      ]
    ]
  ]
}
