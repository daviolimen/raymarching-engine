# Roteiro de Apresentação — Engine de Raymarching em Tempo Real

**Duração total estimada:** 9 a 10 minutos (~2 a 3 minutos por integrante, 15 slides)  
**Público-alvo:** Geral / não necessariamente técnico — foco em analogias visuais e clareza.

---

## Parte 1 — Jake Werner: A Ideia Geral (~2 min 15s)
**Slides 1, 2, 3 e 4** *(ver também `parte1_stichpunkte.md` para versão em tópicos curtos)*

- **Slide 1 (Capa) — ~20s:**
  - *"Olá a todos! Hoje vamos mostrar uma engine 3D em tempo real usando **raymarching**. Nossa apresentação tem quatro partes: eu começo com a ideia geral e arquitetura; o(a) [Integrante 2] explica SDFs e Sphere Tracing; o(a) [Integrante 3] fala sobre fusão suave e iluminação; e o(a) [Integrante 4] fecha com animação, desempenho e uma demonstração ao vivo."*
- **Slide 2 (Triângulos vs. Função de Distância) — ~40s:**
  - *"Normalmente, jogos e programas 3D representam objetos com malhas de triângulos — muitos dados de vértices e faces. Isso funciona muito bem, mas torna difícil fundir ou recortar formas dinamicamente. No nosso projeto, descrevemos cada objeto com uma única regra matemática de distância — para a esfera, é só 'distância até o centro menos o raio'. Assim temos matemática simples, formas muito fáceis de combinar e um algoritmo ideal para rodar em paralelo na GPU."*
- **Slide 3 (Analogia do Raymarching) — ~40s:**
  - *"Para entender como desenhamos isso, imagine andar em uma sala escura com um sensor mágico que só responde uma pergunta: 'qual é a distância até o objeto mais próximo?'. Se ele diz '3 metros', podemos dar um passo seguro de 3 metros sem bater em nada. Repetimos até a distância ficar quase zero — pronto, encostamos na superfície! A GPU faz isso para todos os pixels ao mesmo tempo, dezenas de vezes por segundo."*
- **Slide 4 (Por Dentro da Engine) — ~30s:**
  - *"Na prática, dividimos o trabalho em dois: a CPU cuida da janela, do mouse, do editor e das animações; e a GPU desenha apenas 1 triângulo na tela inteira para rodar o raymarching em paralelo em cada pixel. Agora o(a) [Integrante 2] explica como cada pixel lança o seu raio."*

---

## Parte 2 — [Integrante 2]: SDFs e Sphere Tracing (~2,5 min)
**Slides 5, 6 e 7**

- **Slide 5 (Da Tela para o Mundo 3D) — ~45s:**
  - *"Obrigado(a), Jake! Como a GPU sabe para onde olhar? Imagine que a câmera é o nosso olho e a tela é uma janelinha logo à frente. Para cada pixel, traçamos uma linha reta que sai da câmera, passa pelo pixel e entra no mundo 3D: `p(t) = ro + t · rd`."*
- **Slide 6 (O Mapa de Distâncias — SDF) — ~50s:**
  - *"Para guiar esse raio, usamos uma Função de Distância com Sinal (SDF). Para qualquer ponto do espaço, ela devolve um número: positivo significa fora do objeto; zero é exatamente a superfície; e negativo significa dentro dele. Na direita, vemos como até arredondar os cantos de uma caixa vira uma conta mínima."*
- **Slide 7 (Passo a Passo: Sphere Tracing) — ~55s:**
  - *"Aqui vemos o **sphere tracing** passo a passo. Em cada parada, o círculo tracejado é uma zona garantidamente vazia. No espaço aberto o raio dá saltos grandes; perto da superfície os passos diminuem até encostar sem nunca atravessar o objeto. Se vai longe demais sem tocar nada, pintamos o céu. Passo agora para o(a) [Integrante 3]."*

---

## Parte 3 — [Integrante 3]: Esculpindo, Fundindo e Iluminando (~2,5 min)
**Slides 8, 9 e 10**

- **Slide 8 (Formas Simples + CSG) — ~45s:**
  - *"Valeu, [Integrante 2]! Implementamos 8 formas básicas — esfera, caixa, toro, cápsula, cilindro, cone e octaedro. Com SDFs, combinamos tudo como massinha: juntar é apenas `min`, furar é inverter o sinal e interseção é `max` — tudo editável ao vivo."*
- **Slide 9 (Fusão Orgânica: Smooth Minimum) — ~50s:**
  - *"O efeito mais marcante aparece quando suavizamos a união. Em cima, duas esferas se encontram com uma quina rígida. Com o **smooth minimum** e um único parâmetro `k`, surge uma ponte orgânica como gotas de líquido — e misturamos as cores suavemente nessa transição."*
- **Slide 10 (Luz, Sombras Suaves e Profundidade) — ~55s:**
  - *"A mesma SDF também calcula a iluminação: primeiro estimamos a normal da superfície para Lambert e brilho especular (Blinn-Phong). Depois, um raio até a luz mede quão perto passou de obstáculos para gerar penumbras suaves. Por fim, 5 checagens curtas ao longo da normal escurecem cantos e contatos com o chão (oclusão ambiente). Agora o(a) [Integrante 4] mostra tudo em movimento e ao vivo!"*

---

## Parte 4 — [Integrante 4]: Movimento, Desempenho e Demonstração (~3 min)
**Slides 11, 12, 13, (14 backup) e 15**

- **Slide 11 (Animações) — ~35s:**
  - *"Obrigado(a), [Integrante 3]! Adicionamos quatro movimentos na CPU: órbita, oscilação, quique parabólico e giro. Quando objetos animados se aproximam, a ponte líquida do smooth min aparece e se desfaz sozinha."*
- **Slide 12 (Desempenho — 2,1× Mais Rápido) — ~40s:**
  - *"No início, a cena completa rodava a 27,6 FPS. Colocando uma esfera envolvente barata ao redor de cada objeto, pulamos o cálculo detalhado sempre que o raio está longe — dobrando a velocidade para 58,3 FPS (2,1×) sem perda visual! E o controle de resolução chega a quase 100 FPS."*
- **Slide 13 (Demonstração ao Vivo) — ~1 min 15s:**
  - *(Executar `./build/raymarcher` — ou usar o Slide 14 como backup)*:
    1. **Preset Galeria:** girar a câmera, mostrar as 8 formas, sombras suaves e AO.
    2. **Preset Fusão:** ajustar `k` ao vivo.
    3. **Preset Dança:** pontes líquidas dinâmicas.
    4. **Depuração:** alternar para **Heatmap** e **Normais**.
- **Slide 15 (Conclusão) — ~25s:**
  - *"Vimos como regras matemáticas simples, paralelismo na GPU e otimizações práticas tornam o raymarching viável e expressivo em tempo real. Obrigado pela atenção! Alguma pergunta?"*
