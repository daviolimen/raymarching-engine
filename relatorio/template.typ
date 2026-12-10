// =============================================================================
// Template Acadêmico Moderno para Relatórios Técnicos (Typst)
// Projeto: Engine de Raymarching em Tempo Real — PSI3572
// =============================================================================

// Paleta de cores do documento
#let cor-primaria   = rgb("#1B365D") // Azul-marinho acadêmico
#let cor-destaque   = rgb("#0F766E") // Verde-petróleo (acentos e diagramas)
#let cor-alerta     = rgb("#B45309") // Âmbar (dicas e observações)
#let cor-texto      = rgb("#1E293B") // Grafite escuro (leitura confortável)
#let cor-suave      = rgb("#64748B") // Cinza médio (cabeçalhos/legendas)
#let cor-fundo-card = rgb("#F8FAFC") // Fundo leve para caixas de fórmula
#let cor-borda      = rgb("#CBD5E1") // Borda sutil

// -----------------------------------------------------------------------------
// Componentes auxiliares reutilizáveis
// -----------------------------------------------------------------------------

/// Caixa de intuição / ideia-chave (explicação acessível sem formalismo excessivo)
#let conceito-box(titulo: "Intuição", corpo) = {
  block(
    width: 100%,
    breakable: false,
    fill: rgb("#F0FDFA"),
    stroke: (left: 3pt + cor-destaque, rest: 0.5pt + rgb("#99F6E4")),
    radius: (right: 4pt, left: 0pt),
    inset: (x: 12pt, y: 10pt),
    above: 10pt,
    below: 12pt,
  )[
    #text(font: "Inter", weight: "bold", size: 9.5pt, fill: cor-destaque)[#titulo]
    #v(3pt)
    #set text(size: 10pt, fill: cor-texto)
    #corpo
  ]
}

/// Caixa destacada para fórmulas centrais com legenda amigável
#let formula-box(titulo: none, corpo) = {
  block(
    width: 100%,
    breakable: false,
    fill: cor-fundo-card,
    stroke: 0.75pt + cor-borda,
    radius: 5pt,
    inset: (x: 14pt, y: 11pt),
    above: 10pt,
    below: 12pt,
  )[
    #if titulo != none [
      #text(font: "Inter", weight: "semibold", size: 9pt, fill: cor-primaria)[#titulo]
      #v(4pt)
    ]
    #corpo
  ]
}

/// Caixa de espaço reservado (placeholder) para capturas de tela da engine
#let screenshot-placeholder(
  titulo: "Captura de Tela da Engine",
  descricao: "Substitua este bloco por #image(\"figuras/sua-imagem.png\", width: 90%).",
  dica: none,
  altura: 5.2cm,
) = {
  block(
    width: 100%,
    height: altura,
    breakable: false,
    fill: rgb("#F8FAFC"),
    stroke: (paint: cor-borda, thickness: 1.2pt, dash: "dashed"),
    radius: 6pt,
    inset: 14pt,
  )[
    #align(center + horizon)[
      #box(
        fill: rgb("#E2E8F0"),
        radius: 4pt,
        inset: (x: 8pt, y: 3pt),
      )[
        #text(font: "Inter", size: 8pt, weight: "bold", fill: cor-primaria)[ESPAÇO PARA CAPTURA DE TELA]
      ]
      #v(6pt)
      #text(font: "Inter", size: 10.5pt, weight: "semibold", fill: cor-texto)[#titulo]
      #v(4pt)
      #text(font: "Inter", size: 8.8pt, fill: cor-suave)[#descricao]
      #if dica != none [
        #v(5pt)
        #text(font: "JetBrainsMono NF", size: 7.8pt, fill: cor-destaque)[#dica]
      ]
    ]
  ]
}

// -----------------------------------------------------------------------------
// Função principal do template
// -----------------------------------------------------------------------------
#let relatorio(
  titulo: "Título do Relatório",
  subtitulo: none,
  instituicao: "Escola Politécnica da Universidade de São Paulo",
  disciplina: "PSI3572 — Computação Visual",
  autores: (
    (nome: "[Nome do Integrante 1]", nusp: "NUSP: 00000000"),
  ),
  professor: "[Nome do(a) Docente]",
  local: "São Paulo",
  data: "2026",
  resumo: none,
  palavras-chave: (),
  mostrar-sumario: true,
  corpo,
) = {
  // Metadados do PDF
  set document(
    title: titulo,
    author: autores.map(a => a.nome),
  )

  // Idioma português brasileiro (hifenização e rótulos automáticos)
  set text(
    lang: "pt",
    region: "BR",
    font: ("Libertinus Serif", "Linux Libertine O", "Liberation Serif"),
    size: 10.5pt,
    fill: cor-texto,
  )

  set par(
    justify: true,
    leading: 0.68em,
    spacing: 0.9em,
  )

  // Configuração de página (com cabeçalho/rodapé suprimidos na capa)
  set page(
    paper: "a4",
    margin: (top: 2.5cm, bottom: 2.4cm, left: 2.4cm, right: 2.4cm),
    header: context {
      if counter(page).get().first() > 1 [
        #set text(font: "Inter", size: 8.2pt, fill: cor-suave)
        #grid(
          columns: (1fr, auto),
          align: (left, right),
          [#disciplina],
          [#titulo],
        )
        #v(-6pt)
        #line(length: 100%, stroke: 0.5pt + cor-borda)
      ]
    },
    footer: context {
      if counter(page).get().first() > 1 [
        #line(length: 100%, stroke: 0.5pt + cor-borda)
        #v(-4pt)
        #set text(font: "Inter", size: 8.2pt, fill: cor-suave)
        #grid(
          columns: (1fr, auto),
          align: (left, right),
          [#instituicao],
          [Página #counter(page).display("1 / 1", both: true)],
        )
      ]
    },
  )

  // Numeração e estilo de títulos
  set heading(numbering: "1.1")

  show heading.where(level: 1): it => {
    v(14pt, weak: true)
    block(breakable: false)[
      #text(font: "Inter", size: 14.5pt, weight: "bold", fill: cor-primaria)[
        #if it.numbering != none {
          text(fill: cor-destaque)[#counter(heading).display(it.numbering) ]
        }
        #it.body
      ]
      #v(-5pt)
      #line(length: 100%, stroke: 1.2pt + cor-primaria.lighten(65%))
    ]
    v(6pt, weak: true)
  }

  show heading.where(level: 2): it => {
    v(11pt, weak: true)
    block(breakable: false)[
      #text(font: "Inter", size: 11.5pt, weight: "semibold", fill: cor-primaria)[
        #if it.numbering != none {
          text(fill: cor-suave)[#counter(heading).display(it.numbering) ]
        }
        #it.body
      ]
    ]
    v(4pt, weak: true)
  }

  show heading.where(level: 3): it => {
    v(8pt, weak: true)
    block(breakable: false)[
      #text(font: "Inter", size: 10.5pt, weight: "semibold", fill: cor-destaque)[#it.body]
    ]
    v(3pt, weak: true)
  }

  // Estilo de código inline e em bloco
  show raw.where(block: false): it => box(
    fill: rgb("#F1F5F9"),
    inset: (x: 3.5pt, y: 1pt),
    outset: (y: 1.5pt),
    radius: 3pt,
  )[
    #text(font: ("JetBrainsMono NF", "DejaVu Sans Mono"), size: 8.8pt, fill: cor-primaria)[#it]
  ]

  show raw.where(block: true): it => block(
    width: 100%,
    fill: rgb("#F8FAFC"),
    stroke: 0.6pt + cor-borda,
    radius: 5pt,
    inset: 10pt,
    above: 8pt,
    below: 10pt,
  )[
    #set text(font: ("JetBrainsMono NF", "DejaVu Sans Mono"), size: 8.4pt, fill: cor-texto)
    #it
  ]

  // Estilo de figuras e legendas
  show figure: it => {
    v(8pt, weak: true)
    align(center)[
      #it.body
      #v(4pt)
      #block(width: 92%)[
        #set text(font: "Inter", size: 8.8pt, fill: cor-suave)
        #it.caption
      ]
    ]
    v(10pt, weak: true)
  }

  // Estilo de tabelas
  set table(
    stroke: (x, y) => (
      top: if y == 0 { 1.2pt + cor-primaria } else if y == 1 { 0.8pt + cor-primaria } else { 0.4pt + cor-borda },
      bottom: 0.6pt + cor-borda,
      left: none,
      right: none,
    ),
    inset: (x: 8pt, y: 6pt),
    fill: (_, y) => if y == 0 { rgb("#EFF6FF") } else if calc.odd(y) { white } else { rgb("#F8FAFC") },
  )
  show table.cell.where(y: 0): set text(font: "Inter", weight: "bold", size: 9pt, fill: cor-primaria)
  show table.cell: set text(size: 9.3pt)

  // Links
  show link: set text(fill: cor-destaque)

  // ===========================================================================
  // CAPA
  // ===========================================================================
  page(margin: (top: 2.0cm, bottom: 2.0cm, left: 2.4cm, right: 2.4cm))[
    // Faixa superior decorativa
    #rect(width: 100%, height: 6pt, fill: cor-primaria, radius: 2pt)
    #v(0.9cm)

    // Cabeçalho institucional
    #text(font: "Inter", size: 10pt, weight: "semibold", tracking: 0.06em, fill: cor-destaque)[
      #upper(instituicao)
    ]
    #v(4pt)
    #text(font: "Inter", size: 11pt, fill: cor-suave)[#disciplina]

    #v(1.5cm)

    // Título e subtítulo
    #text(font: "Inter", size: 25pt, weight: "bold", fill: cor-primaria, tracking: -0.02em)[
      #par(leading: 0.45em, justify: false)[#titulo]
    ]
    #if subtitulo != none [
      #v(8pt)
      #text(font: "Inter", size: 12.5pt, fill: cor-suave)[
        #par(leading: 0.55em, justify: false)[#subtitulo]
      ]
    ]

    #v(12pt)
    #line(length: 4.5cm, stroke: 2.5pt + cor-destaque)

    #v(1.2cm)

    // Bloco de autores e docente
    #grid(
      columns: (1fr, 1fr),
      gutter: 16pt,
      [
        #text(font: "Inter", size: 8.5pt, weight: "bold", tracking: 0.08em, fill: cor-suave)[AUTORES]
        #v(5pt)
        #for autor in autores [
          #text(font: "Inter", size: 10.2pt, weight: "semibold", fill: cor-texto)[#autor.nome]
          #if "nusp" in autor [
            #linebreak()
            #text(font: "Inter", size: 8.6pt, fill: cor-suave)[#autor.nusp]
          ]
          #v(5pt)
        ]
      ],
      [
        #text(font: "Inter", size: 8.5pt, weight: "bold", tracking: 0.08em, fill: cor-suave)[DOCENTE RESPONSÁVEL]
        #v(5pt)
        #text(font: "Inter", size: 10.2pt, weight: "semibold", fill: cor-texto)[#professor]
        #v(14pt)
        #text(font: "Inter", size: 8.5pt, weight: "bold", tracking: 0.08em, fill: cor-suave)[TECNOLOGIAS]
        #v(4pt)
        #text(font: "Inter", size: 9.4pt, fill: cor-texto)[C++20 · OpenGL 3.3 · GLSL · GLFW · Dear ImGui]
      ],
    )

    // Resumo opcional na capa
    #if resumo != none [
      #v(0.8cm)
      #block(
        width: 100%,
        breakable: false,
        fill: cor-fundo-card,
        stroke: (left: 3pt + cor-primaria, rest: 0.5pt + cor-borda),
        radius: (right: 5pt, left: 0pt),
        inset: 12pt,
      )[
        #text(font: "Inter", size: 8.8pt, weight: "bold", tracking: 0.06em, fill: cor-primaria)[RESUMO]
        #v(4pt)
        #set text(size: 9.4pt)
        #resumo
        #if palavras-chave.len() > 0 [
          #v(6pt)
          #text(font: "Inter", size: 8.4pt, weight: "semibold", fill: cor-destaque)[Palavras-chave: ]
          #text(font: "Inter", size: 8.4pt, fill: cor-suave)[#palavras-chave.join(" · ")]
        ]
      ]
    ]

    #v(1fr)
    #line(length: 100%, stroke: 0.6pt + cor-borda)
    #v(4pt)
    #grid(
      columns: (1fr, auto),
      align: (left, right),
      text(font: "Inter", size: 9pt, fill: cor-suave)[Relatório Técnico de Projeto],
      text(font: "Inter", size: 9pt, weight: "semibold", fill: cor-primaria)[#local, #data],
    )
  ]

  // ===========================================================================
  // SUMÁRIO
  // ===========================================================================
  if mostrar-sumario {
    show outline.entry.where(level: 1): it => {
      v(4pt, weak: true)
      text(font: "Inter", weight: "semibold", size: 10pt, fill: cor-primaria)[#it]
    }
    show outline.entry.where(level: 2): it => {
      text(font: "Inter", size: 9.2pt, fill: cor-texto)[#it]
    }
    outline(
      title: [
        #text(font: "Inter", size: 14.5pt, weight: "bold", fill: cor-primaria)[Sumário]
        #v(-4pt)
        #line(length: 100%, stroke: 1.2pt + cor-primaria.lighten(65%))
        #v(6pt)
      ],
      indent: 1.4em,
      depth: 2,
    )
    pagebreak()
  }

  // Corpo do documento
  corpo
}
