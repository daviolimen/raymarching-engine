#import "template.typ": relatorio, conceito-box, formula-box, screenshot-placeholder

// =============================================================================
// CONFIGURAÇÃO DO RELATÓRIO (edite aqui os dados do grupo antes da entrega)
// =============================================================================
#show: relatorio.with(
  titulo: "Engine de Raymarching em Tempo Real",
  subtitulo: [Fundamentos Matemáticos, Arquitetura Gráfica e Implementação em #box[C++20] e #box[OpenGL 3.3]],
  instituicao: "Escola Politécnica da Universidade de São Paulo",
  disciplina: "PSI3572 — Computação Visual",
  autores: (
    (nome: "Jake Werner", nusp: "NUSP: 18404470"),
    (nome: "[Nome do Integrante 2]", nusp: "NUSP: 00000000"),
    (nome: "[Nome do Integrante 3]", nusp: "NUSP: 00000000"),
    (nome: "[Nome do Integrante 4]", nusp: "NUSP: 00000000"),
  ),
  professor: "[Nome do(a) Docente]",
  local: "São Paulo",
  data: "2026",
  resumo: [
    Este relatório apresenta o desenvolvimento de uma engine gráfica de _raymarching_ em tempo real construída em C++20 e OpenGL 3.3 para a disciplina PSI3572 — Computação Visual. Em contraste com a rasterização tradicional baseada em malhas de triângulos, a engine representa toda a cena de forma implícita por meio de Funções de Distância com Sinal (_Signed Distance Fields_ — SDFs) e determina as interseções de cada pixel por meio do algoritmo de _sphere tracing_. São explicados, de forma visual e acessível, os pilares matemáticos que sustentam o projeto: o sistema de coordenadas e geração de raios, as primitivas geométricas e suas transformações, a fusão suave de objetos (_smooth minimum_), o modelo de iluminação local com sombras suaves e oclusão ambiente, além das técnicas de animação paramétrica e otimização de desempenho em tempo real.
  ],
  palavras-chave: (
    "Raymarching",
    "Sphere Tracing",
    "Signed Distance Fields (SDF)",
    "Smooth Minimum",
    "OpenGL / GLSL",
    "Computação Gráfica",
  ),
)

// =============================================================================
// 1. INTRODUÇÃO E IDEIA GERAL
// =============================================================================
= Introdução e Ideia Geral

Na computação gráfica em tempo real, a abordagem mais conhecida para desenhar cenas 3D é a *rasterização*: cada objeto é aproximado por milhares de triângulos, que são projetados na tela pela placa de vídeo (GPU) para descobrir quais pixels eles cobrem.

Neste projeto, exploramos uma abordagem diferente e matematicamente elegante chamada *raymarching* (marcha de raios). Em vez de armazenar listas de vértices e triângulos, toda a cena é descrita por uma única *função matemática* que responde a uma pergunta simples para qualquer ponto $p$ do espaço 3D:

#conceito-box(titulo: "A Ideia Central em Uma Frase")[
  *"Estou no ponto $p$ do espaço. Qual é a distância até a superfície mais próxima da cena?"* — Com apenas essa resposta, conseguimos lançar um raio a partir de cada pixel da tela e caminhar passo a passo até encontrar os objetos, calcular suas sombras e iluminá-los em tempo real.
]

Essa mudança de paradigma traz vantagens muito interessantes: superfícies curvas (como esferas e toros) são *exatas* — sem facetas ou serrilhados geométricos, mesmo ao aproximar muito a câmera — e dois objetos podem se *fundir organicamente* como gotas de líquido usando apenas algumas linhas de código no _shader_.

#figure(
  table(
    columns: (1.1fr, 1.5fr, 1.5fr),
    align: (left, left, left),
    [Critério], [Rasterização Tradicional], [Raymarching com SDFs (este projeto)],
    [_Representação da cena_], [Malhas de triângulos (vértices e faces)], [Funções matemáticas implícitas (SDFs)],
    [_Fluxo de cálculo_], [Por triângulo: projeta na tela e preenche pixels], [Por pixel: lança um raio e marcha até a superfície],
    [_Curvas e suavidade_], [Aproximadas por subdivisão de polígonos], [Geometria analítica contínua e exata],
    [_Fusão de objetos_], [Complexa (exige reconstrução de malha)], [Natural e imediata via _smooth minimum_],
    [_Custo computacional_], [Cresce com o número de triângulos], [Cresce com a resolução e a complexidade da cena],
  ),
  caption: [Comparação conceitual entre a rasterização convencional e o raymarching baseado em SDFs.],
)

== Objetivos e Funcionalidades da Engine

A engine desenvolvida em *C++20* e *OpenGL 3.3* implementa um ambiente interativo completo, permitindo editar a cena e observar os efeitos matemáticos em tempo real:

- *8 primitivas geométricas exatas ou seguras:* esfera, caixa, caixa arredondada, toro, cápsula, cilindro, cone truncado e octaedro (além do plano do chão).
- *Operações booleanas suaves (CSG):* união, subtração e interseção com transição contínua (`smin`/`smax`) e mistura suave de cores na região de fusão.
- *Iluminação realista:* luz direcional (Lambert), brilho especular (Blinn-Phong), sombras suaves com penumbra, oclusão ambiente (AO), névoa atmosférica e correção de gama.
- *Animação e interatividade:* câmera orbital controlada pelo mouse, editor de cena via _Dear ImGui_, três _presets_ prontos (_Galeria_, _Fusão_ e _Dança_), modos de visualização de depuração e recarregamento instantâneo de _shaders_ (_hot-reload_).

// =============================================================================
// 2. ARQUITETURA DA ENGINE E PIPELINE OPENGL
// =============================================================================
= Arquitetura da Engine e Pipeline OpenGL

Embora o OpenGL seja tradicionalmente usado para rasterizar geometria 3D complexa, nossa engine utiliza o pipeline gráfico de forma minimalista: a GPU é usada essencialmente como um *processador massivamente paralelo de pixels*.

A cada quadro, a CPU atualiza a posição da câmera e dos objetos animados e envia esses dados para a GPU por meio de variáveis _uniform_. Em seguida, o _vertex shader_ (`shaders/fullscreen.vert`) gera um *único triângulo gigante* que cobre completamente a tela — sem sequer precisar de um _Vertex Buffer Object_ (VBO) tradicional. A placa de vídeo então dispara o _fragment shader_ (`shaders/raymarch.frag`) em paralelo para cada pixel da imagem, onde todo o algoritmo de raymarching e iluminação é executado.

#figure(
  image("figuras/pipeline.svg", width: 100%),
  caption: [Arquitetura da engine: a CPU gerencia interface, câmera e animações, enquanto a GPU executa o raymarching de forma paralela para cada pixel no _fragment shader_.],
)

A organização do código-fonte separa claramente a lógica de aplicação da matemática de renderização:

#figure(
  table(
    columns: (1.2fr, 2.6fr),
    align: (left, left),
    [Arquivo], [Responsabilidade no Projeto],
    [`src/main.cpp`], [Criação da janela (GLFW), laço principal, câmera orbital, controles de renderização (ImGui) e _framebuffer_ (FBO) para escala de resolução.],
    [`src/scene.{hpp,cpp}`], [Estrutura dos objetos da cena (até 32 objetos), _presets_ (_Galeria_, _Fusão_, _Dança_), cálculo de animações, raios envolventes e envio de _uniforms_.],
    [`src/shader.{hpp,cpp}`], [Leitura, compilação, linkagem e recarregamento em tempo de execução dos _shaders_ (tecla `R`), mantendo o _shader_ anterior ativo em caso de erro.],
    [`shaders/fullscreen.vert`], [Gera o triângulo de tela cheia diretamente a partir de `gl_VertexID`.],
    [`shaders/raymarch.frag`], [Núcleo matemático na GPU: câmera, SDFs, _smooth CSG_, _culling_, _sphere tracing_, normais, iluminação, sombras, AO, névoa e modos de depuração.],
  ),
  caption: [Estrutura modular do repositório da engine.],
)

// =============================================================================
// 3. SISTEMA DE COORDENADAS, CÂMERA E RAIOS
// =============================================================================
= Sistema de Coordenadas, Câmera e Geração de Raios

O primeiro passo para renderizar uma imagem por raymarching é responder: _para qual direção do mundo 3D cada pixel da tela está olhando?_

== Coordenadas do Mundo e Coordenadas da Tela

No nosso sistema de coordenadas 3D do mundo, adotamos a convenção clássica da computação gráfica: o eixo $X$ aponta para a direita, o eixo $Y$ aponta para cima (com o plano do chão fixado em $y = 0$) e o eixo $Z$ define a profundidade.

Na tela, cada fragmento recebe sua posição em pixels `gl_FragCoord.xy`. Para que a imagem não fique distorcida quando o usuário redimensiona a janela, convertemos essas coordenadas para um sistema normalizado $u v = (u, v)$ centrado no meio da tela:

#formula-box(titulo: "Normalização das Coordenadas do Pixel")[
  $ u v = frac(2 dot "gl_FragCoord.xy" - "uResolution", min("largura", "altura")) $
  O centro da tela corresponde a $(0, 0)$, e a divisão pela menor dimensão garante que um círculo na cena continue circular em qualquer proporção de janela.
]

== Base Ortonormal da Câmera e Equação do Raio

A câmera orbital possui uma posição no espaço (`uCamPos`, que chamamos de origem do raio $r_o$) e um ponto-alvo para o qual está olhando (`uCamTarget`). A partir desses dois pontos, construímos três vetores unitários perpendiculares entre si — a *base da câmera*:

1. *`forward`* (frente): aponta da câmera diretamente para o alvo.
2. *`right`* (direita): obtido pelo produto vetorial entre `forward` e o vetor "para cima" do mundo $(0, 1, 0)$.
3. *`up`* (cima da câmera): obtido pelo produto vetorial entre `right` e `forward`, garantindo que os três eixos formem um sistema ortogonal perfeito.

Com essa base, posicionamos um "plano de imagem virtual" à frente da câmera a uma distância focal controlada pelo ângulo de visão (`uFov`): $"focal" = 1 \/ tan("FOV" / 2)$. Cada pixel $(u, v)$ define então a direção unitária $r_d$ de um raio que parte de $r_o$:

#formula-box(titulo: "Equação Paramétrica do Raio")[
  $ r_d = "normalize"(u dot "right" + v dot "up" + "focal" dot "forward") $
  $ p(t) = r_o + t dot r_d, quad t >= 0 $
  Como $r_d$ tem comprimento unitário ($norm(r_d) = 1$), o parâmetro escalar $t$ mede *exatamente a distância percorrida* ao longo do raio a partir da câmera.
]

#figure(
  image("figuras/camera_coords.svg", width: 100%),
  caption: [Sistema de coordenadas 3D do mundo, base ortonormal da câmera (`right`, `up`, `forward`), plano de imagem normalizado (`uv`) e o raio $p(t) = r_o + t dot r_d$ atravessando o pixel até atingir a superfície.],
)

// =============================================================================
// 4. FUNÇÕES DE DISTÂNCIA COM SINAL (SDFs) E PRIMITIVAS
// =============================================================================
= Funções de Distância com Sinal (SDFs) e Primitivas

Uma *Função de Distância com Sinal* (_Signed Distance Function_, ou SDF) é uma função $f : RR^3 -> RR$ que associa a cada ponto $p$ do espaço a menor distância até a borda de um objeto, acompanhada de um sinal que indica se estamos fora ou dentro dele:

- *$f(p) > 0$:* o ponto $p$ está *fora* do objeto, e existe uma esfera imaginária de raio $f(p)$ ao redor de $p$ completamente vazia.
- *$f(p) = 0$:* o ponto $p$ está *exatamente sobre a superfície* do objeto.
- *$f(p) < 0$:* o ponto $p$ está *dentro* do volume do objeto.

#conceito-box(titulo: "Exemplo Intuitivo: A Esfera")[
  Considere uma esfera de raio $r$ centrada na origem $(0, 0, 0)$. A distância de um ponto $p$ até a origem é $norm(p)$. Logo, a distância até a casca da esfera é simplesmente:
  $ "sdSphere"(p, r) = norm(p) - r $
  Se $p$ estiver longe ($norm(p) > r$), o resultado é positivo; se estiver na casca ($norm(p) = r$), dá zero; se estiver dentro ($norm(p) < r$), fica negativo.
]

#figure(
  image("figuras/sdf_isolines.svg", width: 100%),
  caption: [Visualização em corte 2D das isolinhas (curvas de distância constante) para a esfera e para a caixa. Note como as isolinhas externas da caixa se arredondam naturalmente nos cantos — propriedade usada para criar a caixa arredondada subtraindo apenas um raio $r$.],
)

== Primitivas Implementadas na Engine

Todas as 8 primitivas da engine são definidas inicialmente centradas na origem do espaço local, usando fórmulas analíticas compactas baseadas em @quilez:

#figure(
  table(
    columns: (1.1fr, 1.3fr, 1.9fr),
    align: (left, left, left),
    [Primitiva], [Parâmetros], [Ideia Matemática da SDF],
    [_Esfera_], [Raio $r$], [Distância à origem menos o raio: $norm(p) - r$.],
    [_Caixa_], [Meias-dimensões $b$], [Usa simetria `abs(p)` para reduzir ao 1º octante e combina distâncias externa e interna.],
    [_Caixa Arred._], [Dimensões $b$, raio $r$], [Encolhe a caixa em $r$ e "infla" a superfície subtraindo $r$: $"sdBox"(p, b - r) - r$.],
    [_Toro_], [Raios $(R, r)$], [Reduz para 2D medindo a distância ao anel central de raio $R$ no plano $X Z$, depois subtrai $r$.],
    [_Cápsula_], [Meio comp. $h$, raio $r$], [Projeta $p$ sobre o segmento vertical $[-h, h]$ e subtrai o raio $r$.],
    [_Cilindro_], [Raio $r$, meia-altura $h$], [Aproveita simetria radial no plano $X Z$ e reduz o problema a um retângulo 2D.],
    [_Cone Trunc._], [Altura $h$, raios $r_1, r_2$], [Projeta no plano radial e calcula a menor distância até as tampas ou a parede inclinada.],
    [_Octaedro_], [Tamanho $s$], [Limite inferior rápido usando norma $L_1$: $(abs(p_x) + abs(p_y) + abs(p_z) - s) / sqrt(3)$.],
  ),
  caption: [Resumo das oito primitivas suportadas pelo editor de cena em `shaders/raymarch.frag`.],
)

== Posição e Rotação: Movendo o Espaço ao Contrário

Como todas as fórmulas acima assumem que o objeto está centrado na origem e alinhado aos eixos, como fazemos para colocar uma caixa rotacionada em uma posição arbitrária `pos`?

Em vez de alterar a fórmula matemática do objeto, aplicamos a *transformação inversa* ao ponto de consulta $p$, levando-o para o referencial local do objeto (`toLocal` no _shader_):

#formula-box(titulo: "Transformação para o Espaço Local do Objeto")[
  $ q = R^top dot (p - "pos") $
  Primeiro subtraímos a posição `pos` do objeto; depois multiplicamos pela transposta da matriz de rotação $R$ (que, por ser ortogonal, equivale à sua inversa $R^(-1)$). Como translações e rotações preservam distâncias, a SDF continua exata.
]

// =============================================================================
// 5. O ALGORITMO DE SPHERE TRACING
// =============================================================================
= O Algoritmo de Sphere Tracing

Saber a distância de um ponto $p$ até a superfície mais próxima não nos diz diretamente _em qual direção_ essa superfície está — apenas nos garante que *nada existe dentro de uma esfera de raio $d = f(p)$ ao redor de $p$*.

Essa propriedade (conhecida matematicamente como condição _1-Lipschitz_, isto é, a distância nunca cresce mais rápido do que o passo que damos) é a base do algoritmo de *sphere tracing*, proposto por John C. Hart @hart1996.

== Como a Marcha Funciona Passo a Passo

Começamos na posição da câmera ($t_0 = 0$) e avançamos ao longo do raio $p(t) = r_o + t dot r_d$ repetindo dois passos muito simples:

1. Avaliamos a SDF da cena completa no ponto atual: $d_i = "map"(r_o + t_i dot r_d)$.
2. Como a esfera de raio $d_i$ está garantidamente livre de obstáculos, damos um passo seguro exatamente desse tamanho: $t_(i+1) = t_i + d_i$.

Quando o raio está longe dos objetos, $d_i$ é grande e ele dá saltos enormes pelo espaço vazio. Conforme se aproxima de uma superfície, $d_i$ diminui automaticamente e os passos ficam menores, até encostar na superfície sem nunca atravessá-la.

#figure(
  image("figuras/sphere_tracing.svg", width: 100%),
  caption: [Execução passo a passo do _sphere tracing_ em 2D. Cada círculo tracejado representa a região segura de raio $d_i = f(p_i)$; o raio avança até a borda de cada esfera até atingir a superfície dentro da tolerância $epsilon$.],
)

== Critérios de Parada e Raios Rasantes

Na prática, o raio se aproxima assintoticamente da superfície sem atingir $d_i = 0$ exato em aritmética de ponto flutuante. Por isso, o laço `march()` em `shaders/raymarch.frag` usa três critérios de parada:

#figure(
  table(
    columns: (1.2fr, 1.6fr, 1.2fr),
    align: (left, left, left),
    [Condição], [Interpretação], [Resultado],
    [`d < uSurfEps` ($epsilon$)], [O ponto chegou suficientemente perto da superfície.], [_Acerto_ na distância $t$.],
    [`t > uMaxDist`], [O raio percorreu toda a cena sem encontrar nada.], [_Fundo_ (cor do céu).],
    [`i == uMaxSteps`], [Esgotou o limite máximo de iterações por pixel.], [_Fundo_ (aproximação).],
  ),
  caption: [Critérios de parada do laço de _sphere tracing_.],
)

#conceito-box(titulo: "Por que as Bordas Custam Mais Caro?")[
  Um raio que vai de frente contra uma esfera dá poucos passos largos e para rapidamente. Já um *raio rasante*, que passa quase tangenciando a silhueta de um objeto, encontra valores de $d_i$ muito pequenos por vários passos seguidos sem chegar a acertar a superfície. É por isso que, no modo de depuração _Heatmap de Passos_, os contornos dos objetos e a linha do horizonte aparecem "mais quentes" (maior número de iterações).
]

// =============================================================================
// 6. COMPOSIÇÃO DE CENA: CSG E SMOOTH MINIMUM
// =============================================================================
= Composição de Cena: CSG e Smooth Minimum

Para montar cenas ricas a partir de primitivas simples, usamos *Geometria Sólida Construtiva* (_Constructive Solid Geometry_ — CSG). Com SDFs, combinar dois objetos $A$ e $B$ (cujas distâncias no ponto $p$ são $a = f_A (p)$ e $b = f_B (p)$) resume-se a operações elementares:

- *União ($A union B$):* $min(a, b)$ — a distância até o conjunto é a distância até o objeto mais próximo.
- *Interseção ($A inter B$):* $max(a, b)$ — um ponto só está dentro de ambos se ambas as distâncias forem negativas.
- *Subtração ($A without B$):* $max(a, -b)$ — inverte-se o sinal de $B$ (trocando dentro por fora) e faz-se a interseção com $A$.

Na nossa engine, os objetos são avaliados *em cadeia*, na ordem em que aparecem no editor: cada objeto combina sua distância com o resultado acumulado dos anteriores, e o plano do chão é unido por último com `min` comum para que os objetos não derretam no piso.

== Da Aresta Viva à Fusão Orgânica (`smin` e `smax`)

A função `min(a, b)` produz uma troca brusca onde $a = b$, criando uma *quina viva* no encontro entre dois sólidos. Para obter o efeito visual característico de fusão orgânica (_metaballs_), substituímos o mínimo comum pelo *smooth minimum polinomial* (`smin`), controlado por um parâmetro de suavidade $k >= 0$:

#formula-box(titulo: "Smooth Minimum Quadrático e Mistura de Cor")[
  $ h = frac(max(k - abs(a - b), 0), k) in [0, 1] $
  $ "smin"(a, b, k) = min(a, b) - frac(h^2 dot k, 4) $
  Fora da faixa de transição ($abs(a - b) >= k$), temos $h = 0$ e o resultado é idêntico ao `min` comum. No ponto de equilíbrio ($a = b$), o termo corretivo afunda a função em $k \/ 4$, criando uma "ponte" contínua e suave (classe $C^1$) entre as duas superfícies. O máximo suave segue diretamente por simetria: $"smax"(a, b, k) = -"smin"(-a, -b, k)$.
]

Além da geometria, a função `sminBlend(a, b, k)` calcula um fator de mistura contínuo entre $0$ e $1$ (derivado das derivadas parciais do `smin`) para interpolar suavemente as cores dos dois objetos na região de transição, evitando cortes abruptos de tonalidade. Importante: mesmo suavizado, o `smin` continua respeitando a condição _1-Lipschitz_, garantindo que o _sphere tracing_ permaneça seguro.

#figure(
  image("figuras/smooth_min.svg", width: 100%),
  caption: [À esquerda: comparação 1D entre `min(x, 0)` (quina em $x = 0$) e `smin(x, 0, k)` (curva suave com afundamento máximo $k\/4$ na faixa $[-k, k]$). À direita: efeito visual em duas esferas com união rígida ($k = 0$) versus união suave ($k > 0$) com mistura de cor.],
)

// =============================================================================
// 7. ILUMINAÇÃO, SOMBRAS SUAVES E OCLUSÃO AMBIENTE
// =============================================================================
= Iluminação, Sombras Suaves e Oclusão Ambiente

Depois que o _sphere tracing_ descobre o ponto de interseção $p$ na superfície, precisamos calcular a cor final do pixel.

== Encontrando a Normal da Superfície

Para saber como a luz incide em um ponto, precisamos do vetor *normal* $n$, perpendicular à superfície e apontando para fora. Em uma SDF, a direção em que a distância cresce mais rapidamente é justamente o *gradiente* $nabla f(p)$. Como a cena é uma combinação arbitrária de primitivas e operações suaves, aproximamos esse gradiente numericamente por *diferenças finitas* (`calcNormal`), avaliando `map` em $p$ e em três pequenos deslocamentos de tamanho $h = epsilon$ nos eixos $X$, $Y$ e $Z$, e normalizando o vetor resultante.

== Modelo Local: Difusa de Lambert e Especular de Blinn-Phong

A iluminação direta utiliza uma luz direcional distante (como o Sol), definida pela direção unitária $l$ (do ponto para a luz) e cor $c_"luz"$:

- *Parcela difusa (Lambert):* superfícies foscas espalham luz igualmente em todas as direções; o brilho depende apenas do ângulo $theta$ entre a normal $n$ e a luz $l$, proporcional a $max(n dot l, 0)$.
- *Parcela especular (Blinn-Phong):* para simular reflexos brilhantes @blinn1977, calculamos o *vetor metade* $h = "normalize"(l - r_d)$ entre a direção da luz e a direção da câmera. Quanto mais alinhado $h$ estiver com a normal $n$, mais intenso é o brilho, controlado pelo expoente de brilho $s$ (`uShininess`): $(n dot h)^s$.

== Sombras Suaves, Oclusão Ambiente, Névoa e Gama

Para dar profundidade e realismo à cena, a engine aproveita a própria SDF para calcular efeitos globais aproximados de forma muito econômica:

- *Sombras suaves com penumbra (`softShadow`):* a partir do ponto $p$, lançamos um raio secundário em direção à luz. Em vez de responder apenas "bateu ou não bateu", acompanhamos quão perto o raio passou de qualquer obstáculo ($h = "mapObjects"(p + t dot l)$) em relação à distância já percorrida $t$. A razão $k_"sombra" dot h \/ t$ estima o grau de abertura visível da luz, gerando penumbras suaves que ficam mais difusas conforme o obstáculo está mais distante.
- *Oclusão Ambiente (`calcAO`):* cantos e frestas recebem menos luz indireta. Para estimar isso sem lançar raios aleatórios, damos apenas *5 passos curtos ao longo da normal* ($p + h_i dot n$). Em terreno aberto, a distância até a cena cresce junto com $h_i$; em um canto fechado, $"map"(p + h_i dot n) < h_i$. A diferença acumulada escurece naturalmente as regiões de contato entre os objetos e o chão.
- *Névoa exponencial e correção de gama:* aplicamos atenuação pela lei de Beer-Lambert ($1 - e^(-rho t)$) misturando gradualmente objetos distantes com a cor do céu no horizonte, e convertemos as cores entre o espaço sRGB e o espaço linear ($gamma = 2,2$) para que a iluminação e as misturas de cor se comportem de forma fisicamente coerente.

#figure(
  image("figuras/iluminacao.svg", width: 100%),
  caption: [À esquerda: vetores de iluminação local no ponto $p$ (normal $n$, luz $l$, visão $v = -r_d$ e vetor metade $h$). À direita: esquema da marcha de sombra suave (razão $h \/ t$) e das 5 amostras ao longo da normal para Oclusão Ambiente (AO).],
)

#formula-box(titulo: "Equação Completa de Sombreamento (shade)")[
  $ C = "albedo" dot (k_"amb" dot "AO" + c_"luz" dot max(n dot l, 0) dot "sombra") + c_"luz" dot k_"esp" dot "sombra" dot max(n dot h, 0)^s $
  Em seguida, aplica-se a névoa exponencial em função da distância $t$ e a conversão final para tela $C^(1 \/ 2.2)$.
]

// =============================================================================
// 8. ANIMAÇÃO, DESEMPENHO E VISUALIZAÇÕES DE DEPURAÇÃO
// =============================================================================
= Animação, Desempenho e Visualizações de Depuração

== Animações Paramétricas na CPU

Cada objeto da cena possui uma posição base $p_0$ e pode receber uma trajetória paramétrica atualizada na CPU a cada quadro ($p(t) = p_0 + Delta(t)$), sem necessidade de alterar o _shader_. O tempo $t$ é mantido por um acumulador que permite pausar (barra de espaço) ou ajustar a velocidade global sem saltos. A partir do ângulo de fase $theta(t) = omega t + phi$, quatro modos estão disponíveis:

1. *Órbita (movimento circular):* $Delta(t) = (A cos theta, 0, A sin theta)$, mantendo raio constante $A$ no plano horizontal.
2. *Oscilação (MHS):* $Delta(t) = A dot hat(d) dot sin theta$, movimento harmônico simples ao longo de uma direção normalizada $hat(d)$.
3. *Quique parabólico:* usando a fração de ciclo $u in [0, 1)$, a altura segue $Delta_y(t) = 4 A dot u(1 - u)$, reproduzindo a parábola de gravidade constante.
4. *Giro contínuo (`spin`):* rotação constante em torno do eixo vertical $Y$, combinável com qualquer trajetória acima.

Quando o vão entre dois objetos animados cruza o limiar $k \/ 2$, o `smin` cria e desfaz dinamicamente a ponte líquida entre eles — efeito demonstrado no _preset_ *Dança*.

== Otimização de Desempenho

Como o _sphere tracing_ avalia `map(p)` dezenas de vezes por pixel (câmera, normal, sombra e AO), o principal gargalo de desempenho está no custo de percorrer todos os objetos dentro de `map`. Implementamos duas otimizações complementares:

1. *Escala de resolução (FBO):* permite renderizar o _shader_ em uma fração da resolução da janela (por exemplo, $0,5 times$, reduzindo o número de pixels a $1/4$) e ampliar o resultado na tela.
2. *Culling por esfera envolvente (`canSkip`):* a CPU pré-calcula, para cada objeto, o raio mínimo $R$ de uma esfera que o contém completamente (independente de sua rotação). Na GPU, calculamos primeiro a distância barata até essa esfera: $d_"bound" = norm(p - "pos") - R$. Para operações de *união* ($d_"bound" - d >= k$) e *subtração* ($d_"bound" >= k - d$), se a esfera envolvente já estiver longe o suficiente para não influenciar nem o `smin` nem a mistura de cor, pulamos completamente a avaliação da SDF detalhada daquele objeto.

#figure(
  table(
    columns: (1.8fr, 0.9fr, 0.9fr, 1.4fr),
    align: (left, right, right, left),
    [Configuração (Preset Galeria · 936 × 1018)], [FPS], [ms/quadro], [Observação],
    [Tudo ligado (sem _culling_)], [27,6], [36,2 ms], [Referência inicial],
    [Sem sombras suaves], [34,4], [29,1 ms], [Custo das sombras ≈ 7,1 ms],
    [Sem oclusão ambiente (AO)], [29,9], [33,4 ms], [Custo da AO ≈ 2,8 ms],
    [Escala de resolução $0,5 times$], [98,8], [10,1 ms], [¼ dos pixels → ~3,6× mais rápido],
    [_Com culling por esfera envolvente_], [_58,3_], [_17,2 ms_], [_Ganho de 2,1× sem perda visual_],
  ),
  caption: [Medições de desempenho registradas no projeto (`docs/07-desempenho.md`), médias de 600 quadros com VSync desligado.],
)

== Visualizações de Depuração

Para facilitar a validação matemática e didática do algoritmo, a interface gráfica oferece quatro modos de visualização direta (`uDebugView`): *Normais* (mapeando $(n_x, n_y, n_z)$ para cores RGB), *Heatmap de Passos* (mostrando de azul a vermelho quantas iterações cada pixel gastou), *Fator de Sombra* e *Oclusão Ambiente* isolada.

// =============================================================================
// 9. RESULTADOS E DEMONSTRAÇÃO VISUAL
// =============================================================================
= Resultados e Demonstração Visual

Esta seção destina-se à apresentação das capturas de tela obtidas diretamente na execução da engine (`./build/raymarcher`). Os espaços abaixo estão prontos para serem substituídos pelas imagens finais do grupo.

#figure(
  screenshot-placeholder(
    titulo: "Preset 1 — Galeria de Primitivas",
    descricao: "Insira aqui a captura de tela exibindo as 8 primitivas geométricas com iluminação completa, sombras suaves e oclusão ambiente.",
    dica: "Substituir por: #image(\"figuras/preset_galeria.png\", width: 92%)",
    altura: 5.4cm,
  ),
  caption: [Renderização em tempo real do _preset_ Galeria, evidenciando todas as primitivas suportadas, sombras suaves e contato com o plano do chão.],
)

#grid(
  columns: (1fr, 1fr),
  gutter: 12pt,
  figure(
    screenshot-placeholder(
      titulo: "Preset 2 — Fusão (Smooth CSG)",
      descricao: "Mostre a união suave (smin), mistura de cores e subtração arredondada.",
      dica: "#image(\"figuras/preset_fusao.png\")",
      altura: 4.8cm,
    ),
    caption: [Fusão suave e recorte CSG no _preset_ Fusão.],
  ),
  figure(
    screenshot-placeholder(
      titulo: "Preset 3 — Dança (Animação)",
      descricao: "Capture objetos se aproximando e formando pontes líquidas em movimento.",
      dica: "#image(\"figuras/preset_danca.png\")",
      altura: 4.8cm,
    ),
    caption: [Fusão dinâmica durante a animação no _preset_ Dança.],
  ),
)

#figure(
  screenshot-placeholder(
    titulo: "Modos de Depuração (Normais · Heatmap de Passos · Sombra · AO)",
    descricao: "Monte um mosaico ou insira uma captura mostrando o Heatmap de Passos (evidenciando raios rasantes nas bordas) e o mapa de normais.",
    dica: "Substituir por: #image(\"figuras/debug_views.png\", width: 95%)",
    altura: 4.8cm,
  ),
  caption: [Visualizações de depuração da engine, permitindo inspecionar o campo de normais e o custo computacional por pixel.],
)

// =============================================================================
// 10. CONCLUSÃO
// =============================================================================
= Conclusão

O desenvolvimento desta engine de raymarching demonstrou na prática como conceitos fundamentais de geometria analítica, cálculo vetorial e computação gráfica — como equações paramétricas de raios, funções de distância com sinal, gradientes numéricos e modelos de iluminação local — se integram em um sistema visualmente expressivo e interativo.

Ao substituir malhas poligonais por SDFs executadas em paralelo na GPU, tornou-se possível implementar operações complexas como fusões orgânicas (_smooth minimum_), sombras suaves com penumbra e oclusão ambiente com código compacto e legível. Além disso, a análise de desempenho com o _heatmap_ de passos e a implementação do _culling_ por esfera envolvente evidenciaram a importância de aliar teoria matemática a otimizações práticas, dobrando a taxa de quadros sem comprometer a fidelidade visual.

// =============================================================================
// REFERÊNCIAS
// =============================================================================
#bibliography("referencias.bib", title: "Referências", style: "ieee")
