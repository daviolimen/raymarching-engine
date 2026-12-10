# Roteiro de Apresentação — Engine de Raymarching em Tempo Real

**Duração total estimada:** 9 a 11 minutos (~2 a 3 minutos por integrante)  
**Público-alvo:** Geral / não necessariamente técnico — foco em analogias visuais e clareza.

---

## Parte 1 — [Integrante 1]: A Ideia Geral (~2,5 min)
**Slides 1, 2, 3, 4 e 5**

- **Slide 1 (Capa) & Slide 2 (Roteiro) — ~30s:**
  - *"Olá a todos! Nós desenvolvemos uma engine gráfica 3D em tempo real baseada em uma técnica chamada **raymarching**. Nossa apresentação está dividida em quatro partes: eu vou explicar a ideia geral, o(a) [Integrante 2] vai mostrar como o algoritmo encontra os objetos, o(a) [Integrante 3] vai falar sobre fusão orgânica e iluminação, e o(a) [Integrante 4] vai apresentar animações, desempenho e uma demonstração ao vivo."*
- **Slide 3 (Triângulos vs. Função de Distância) — ~45s:**
  - *"Normalmente, jogos e animações 3D desenham objetos juntando milhares de triângulos — como na esfera da esquerda. Se você chega muito perto, começa a ver as quinas retas. No nosso projeto, fizemos diferente: em vez de guardar triângulos, descrevemos cada forma com uma única regra de distância. Uma esfera vira simplesmente 'distância até o centro menos o raio'. Assim, a curva é perfeitamente lisa em qualquer zoom."*
- **Slide 4 (Analogia do Raymarching) — ~45s:**
  - *"Para entender como desenhamos isso, imagine caminhar em uma sala completamente escura, mas com um sensor mágico que só diz uma coisa: qual é a distância até o objeto mais próximo de você. Se ele diz '3 metros', você sabe que pode dar um passo de 3 metros com total segurança, sem bater em nada. Você repete isso até a distância ficar quase zero — pronto, você encostou no objeto!"*
- **Slide 5 (Visão Geral da Engine) — ~30s:**
  - *"A nossa engine divide o trabalho em dois: a CPU cuida da janela, do mouse e das animações, e a placa de vídeo (GPU) faz essa caminhada ao mesmo tempo para todos os pixels da tela. Agora o(a) [Integrante 2] vai mostrar como cada pixel lança o seu raio."*

---

## Parte 2 — [Integrante 2]: SDFs e Sphere Tracing (~2,5 min)
**Slides 6, 7 e 8**

- **Slide 6 (Da Tela para o Mundo 3D) — ~45s:**
  - *"Obrigado(a), [Integrante 1]! Como a placa de vídeo sabe para onde olhar? Imagine que a câmera é o nosso olho, e a tela do computador é uma janelinha logo à frente. Para cada pontinho (pixel) dessa tela, traçamos uma linha reta que sai do olho, passa pelo pixel e entra no mundo 3D. É esse raio que vai procurar os objetos."*
- **Slide 7 (O Mapa de Distâncias — SDF) — ~50s:**
  - *"Para guiar esse raio, usamos o que chamamos de Mapa de Distâncias com Sinal, ou SDF. Para qualquer ponto do espaço, ele devolve um único número: se for positivo, estamos fora do objeto; se for exatamente zero, estamos na superfície; e se for negativo, estamos dentro dele. Olhem na figura da direita: até para arredondar os cantos de uma caixa, basta afastar um pouquinho esse mapa de distância!"*
- **Slide 8 (Passo a Passo: Sphere Tracing) — ~55s:**
  - *"Aqui vemos o algoritmo funcionando passo a passo — o chamado **sphere tracing**. Em cada parada do raio, desenhamos essa esfera tracejada com o tamanho da distância segura. No espaço vazio, o raio dá saltos gigantes; quando chega perto da superfície, os passos diminuem automaticamente até encostar nela, sem nunca atravessar o objeto. Se o raio vai longe demais sem tocar nada, pintamos aquele pixel com a cor do céu. Passo agora para o(a) [Integrante 3], que vai mostrar como esculpimos e iluminamos a cena."*

---

## Parte 3 — [Integrante 3]: Esculpindo, Fundindo e Iluminando (~2,5 min)
**Slides 9, 10 e 11**

- **Slide 9 (Formas Simples + CSG) — ~45s:**
  - *"Valeu, [Integrante 2]! Com esse mapa de distâncias, implementamos 8 formas básicas — como esfera, caixa, toro, cilindro e cone. O mais legal é que podemos combiná-las como se fossem massinha de modelar: juntar duas formas, furar uma com a outra ou ficar só com a parte em comum — tudo com contas simples e editável ao vivo na nossa interface."*
- **Slide 10 (Fusão Orgânica: Smooth Minimum) — ~50s:**
  - *"Mas o efeito mais marcante do raymarching aparece quando suavizamos essa união. Na figura de cima, duas esferas se encontram com uma quina dura. Com um único controle de suavidade — o **smooth minimum** — surge uma ponte orgânica entre elas, como duas gotas de líquido se juntando! E nós também misturamos as cores suavemente nessa ponte, evitando qualquer corte brusco."*
- **Slide 11 (Luz, Sombras Suaves e Profundidade) — ~55s:**
  - *"Por fim, o mesmo mapa de distâncias nos ajuda a iluminar a cena de forma convincente. Primeiro, descobrimos para onde a superfície está virada para calcular a luz do Sol e o brilho especular. Depois, lançamos um segundo raio em direção ao Sol: se ele passa raspando em outro objeto, gera uma sombra com borda macia (penumbra). E com apenas 5 checagens curtinhas perto da superfície, escurecemos cantos e regiões de contato com o chão — a chamada oclusão ambiente. Agora o(a) [Integrante 4] vai mostrar tudo isso em movimento e ao vivo!"*

---

## Parte 4 — [Integrante 4]: Movimento, Desempenho e Demonstração (~3 min)
**Slides 12, 13, 14, (15 backup) e 16**

- **Slide 12 (Animações) — ~35s:**
  - *"Obrigado(a), [Integrante 3]! Para dar vida à cena, adicionamos quatro movimentos automáticos que a CPU calcula a cada quadro: órbita, oscilação, quique parabólico e giro contínuo. Quando objetos em movimento se aproximam, a ponte líquida do smooth minimum aparece e se desfaz sozinha — criando animações super fluidas."*
- **Slide 13 (Desempenho — 2,1× Mais Rápido) — ~40s:**
  - *"Só que calcular tudo isso para cada pixel custa processamento. No começo, nossa cena completa rodava a 27 quadros por segundo. Para acelerar sem perder nenhuma qualidade visual, colocamos uma 'esfera protetora' invisível em volta de cada objeto: se o raio está longe dela, nem fazemos a conta detalhada daquela forma. Só com esse truque, a velocidade mais que dobrou — foi para 58 FPS! E ainda temos um controle de resolução que chega a quase 100 FPS."*
- **Slide 14 (Demonstração ao Vivo) — ~1 min 15s:**
  - *(Alternar para a janela do `./build/raymarcher` — ou usar o Slide 15 como backup)*:
    1. Mostrar o **Preset Galeria** girando a câmera e destacando sombras suaves e contato no chão.
    2. Trocar para o **Preset Fusão** e mexer no controle `k` para mostrar a fusão/recorte ao vivo.
    3. Trocar para o **Preset Dança** para mostrar as gotas se fundindo e separando em movimento.
    4. Ativar rapidamente o modo **Heatmap de Passos** (mostrando as bordas "mais quentes") e **Normais**.
- **Slide 16 (Conclusão) — ~25s:**
  - *"Em resumo, vimos como ideias matemáticas simples substituem milhares de triângulos, ganham vida em tempo real na placa de vídeo e ficam ainda mais rápidas com otimizações intuitivas. Muito obrigado pela atenção! Ficamos à disposição para perguntas."*
