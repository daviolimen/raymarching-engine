# Roteiro de Apresentação — Engine de Raymarching em Tempo Real

**Duração total estimada:** 10 a 11 minutos (~2 a 3 minutos por integrante, 14 slides + demonstração ao vivo de ~2 min)  
**Público-alvo:** Geral / não necessariamente técnico — foco em analogias visuais e clareza.

---

## Parte 1 — Jake Werner: A Ideia Geral (~2 min 15s)
**Slides 1, 2, 3 e 4** *(ver também `parte1_stichpunkte.md` para versão em tópicos curtos)*

- **Slide 1 (Capa) — ~20s:**
  - *"Olá a todos! Hoje vamos mostrar uma engine 3D em tempo real usando **raymarching**. Nossa apresentação tem quatro partes: eu começo com a ideia geral e arquitetura; o(a) [Integrante 2] explica SDFs e Sphere Tracing; o(a) [Integrante 3] fala sobre fusão suave e iluminação; e Davi fecha com animação, desempenho e uma demonstração ao vivo."*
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
  - *"Valeu, [Integrante 2]! Implementamos 8 formas básicas — esfera, caixa, caixa arredondada, toro, cápsula, cilindro, cone e octaedro. Com SDFs, combinamos tudo como massinha: juntar é apenas `min`, furar é inverter o sinal e interseção é `max` — tudo editável ao vivo."*
- **Slide 9 (Fusão Orgânica: Smooth Minimum) — ~50s:**
  - *"O efeito mais marcante aparece quando suavizamos a união. Em cima, duas esferas se encontram com uma quina rígida. Com o **smooth minimum** e um único parâmetro `k`, surge uma ponte orgânica como gotas de líquido — e misturamos as cores suavemente nessa transição."*
- **Slide 10 (Luz, Sombras Suaves e Profundidade) — ~55s:**
  - *"A mesma SDF também calcula a iluminação: primeiro estimamos a normal da superfície para Lambert e brilho especular (Blinn-Phong). Depois, um raio até a luz mede quão perto passou de obstáculos para gerar penumbras suaves. Por fim, 5 checagens curtas ao longo da normal escurecem cantos e contatos com o chão (oclusão ambiente). Agora Davi mostra tudo em movimento e ao vivo!"*

---

## Parte 4 — Davi: Movimento, Desempenho e Demonstração (~3,5 min)
**Slides 11, 12, 13 → demonstração ao vivo → Slide 14**

- **Slide 11 (Animações) — ~35s:**
  - *"Obrigado, [Integrante 3]! Para dar vida à cena, cada objeto tem uma posição base e um movimento calculado na CPU a cada quadro: órbita circular, oscilação de vai e vem, quique em parábola, como se houvesse gravidade, e giro contínuo. O shader não sabe que existe animação: ele só recebe posições novas a cada quadro."*
  - *"O mais legal é a interação com o smooth min: quando duas formas animadas chegam perto o suficiente, a ponte líquida aparece sozinha, e some quando elas se afastam. Nenhuma linha de código trata esse 'encontro' especificamente."*
- **Slide 12 (Desempenho — 2,1× Mais Rápido) — ~40s:**
  - *"No começo, a Galeria completa rodava a 27,6 FPS. A ideia da otimização é simples: envolvemos cada objeto numa esfera invisível, cuja distância custa uma conta só. Se o ponto está longe dessa esfera, o objeto não pode ser o mais próximo, e pulamos a SDF dele. Resultado: 58,3 FPS, 2,1× mais rápido e a imagem idêntica. Além disso, dá para reduzir a resolução interna ao vivo e chegar perto de 100 FPS."*
- **Slide 13 (O que a Engine Consegue Fazer) — ~25s:**
  - *"Aqui estão capturas reais da engine: as 8 primitivas com sombras suaves e oclusão ambiente, a fusão e o recorte suaves, as pontes líquidas da animação, sombras longas com penumbra, e duas visualizações de depuração: as normais e o heatmap de custo. Agora vamos ver tudo isso rodando ao vivo."*
  - *(Trocar para a janela da engine. O slide 13 fica como plano B caso algo falhe.)*
- **Demonstração ao vivo — ~2 min:** ver o roteiro detalhado abaixo.
- **Slide 14 (Conclusão) — ~25s:**
  - *"Para fechar: vimos que regras de distância bem simples permitem fundir e recortar formas de um jeito natural, que a GPU torna isso viável em tempo real com um raio por pixel, e que uma otimização barata dobrou o desempenho. Obrigado pela atenção! Ficamos à disposição para perguntas, e a engine continua aberta, se quiserem testar alguma coisa."*

---

## Roteiro da Demonstração ao Vivo (~2 min)

### Antes da apresentação (checklist)
- [ ] `cmake --build build` e abrir `./build/raymarcher` **antes** de começar. Deixar a janela maximizada, numa área de trabalho separada, para trocar rápido (Alt+Tab ou Super+número).
- [ ] Testar no projetor/notebook da sala: conferir o FPS no topo do painel "Raymarcher". Se estiver baixo, já deixar a **Escala de resolução** em 0,6–0,75.
- [ ] Deixar o preset **Galeria** carregado e a visualização em **Iluminado**.
- [ ] Lembrete: os atalhos (Espaço, H) **não funcionam enquanto um campo da GUI está focado**. Clique uma vez na área da cena antes de apertar a tecla.

### 1. Galeria: as primitivas e a luz (~25s)
1. Arrastar com o botão esquerdo para girar a câmera e usar a roda para dar zoom.
   - *"Tudo isso é uma única função matemática. Não existe nenhum triângulo na cena: cada pixel está fazendo o sphere tracing agora."*
2. Painel **Raymarcher → Iluminação → Elevação da luz**: descer para ~15°.
   - *"Com o sol baixo, as sombras ficam longas. Reparem que a borda fica mais borrada quanto mais longe do objeto: é a penumbra estimada pela folga h/t do raio de sombra."*
3. **Nitidez (k)**: subir de 8 para ~64 e voltar.
   - *"Esse k controla quão dura é a sombra: valores altos dão sombra de lâmpada pequena, valores baixos, de céu nublado."*

### 2. Fusão: smin ao vivo (~40s)
1. Painel **Cena → Fusão**.
2. Na lista, selecionar **"2. Caixa arredondada (União)"** e arrastar **Suavidade k** de 0,7 até **0**.
   - *"Com k igual a zero, é o min normal: aparece uma aresta viva onde as formas se encontram."*
3. Subir o **k** devagar até ~1,5.
   - *"Aumentando k, a região de transição cresce e a junção vira uma gota. Reparem também nas cores: elas se misturam na mesma região, com o mesmo peso do smin."*
4. Selecionar **"4. Esfera (Subtração)"** e arrastar o **Y da Posição** para cima e para baixo.
   - *"Essa esfera não aparece: ela é subtraída, cavando um buraco com borda arredondada. Isso é o smax, o 'máximo suave'."*
5. (Opcional) Mudar **Operação** para **Interseção** para mostrar que sobra só a parte comum, e voltar para **Subtração**.

### 3. Dança: animação + fusão (~30s)
1. **Cena → Dança**.
   - *"As duas esferas laterais oscilam em oposição de fase, o satélite verde orbita e a gota quica na poça."*
2. Painel **Raymarcher → Animação → Velocidade**: baixar para ~0,3x (câmera lenta).
   - *"A ponte surge quando o vão entre as superfícies fica menor que k/2, e se rompe quando ele volta a crescer."*
3. Apertar **Espaço** no momento em que a ponte está formada (pausa), girar a câmera em volta e apertar **Espaço** de novo.
4. (Opcional) Selecionar **"2. Esfera (União)"**, zerar o **k**: as esferas passam a se atravessar sem ponte. Voltar o k para 0,6.

### 4. Depuração: o que a GPU está fazendo (~20s)
1. **Depuração → Visualização → Heatmap de passos**.
   - *"Azul é barato, vermelho é caro. As bordas dos objetos e a região de fusão são mais quentes, porque o raio passa raspando e dá passos curtos. O horizonte fica vermelho pelo mesmo motivo: o raio corre quase paralelo ao chão."*
2. **Visualização → Normais**.
   - *"Aqui a cor é a normal da superfície, calculada pelo gradiente da SDF: é ela que alimenta toda a iluminação."*
3. Voltar para **Iluminado**.

### 5. Desempenho (opcional, se sobrar tempo, ~15s)
1. Desmarcar **VSync** e mostrar o FPS no topo do painel.
2. Arrastar **Escala de resolução** para 0,5: o FPS sobe. Voltar para 1,0.

### Encerramento da demo
- Apertar **H** para esconder a GUI, girar a câmera uma última vez na Galeria ou na Dança e voltar para os slides (Slide 14).

### Plano B
- Se a engine travar ou não abrir: ficar no **Slide 13** e narrar as capturas na mesma ordem (Galeria → Fusão → Dança → Sombras → Normais → Heatmap).
- Se o FPS cair muito: **Escala de resolução** em 0,5 resolve na hora.
- Se algo for editado errado: clicar no preset de novo restaura a cena original.
