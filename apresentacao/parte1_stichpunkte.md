# Parte 1 (Jake Werner) — Stichpunkte & Ablese-Guide (~2:00–2:20 Min.)

> **Legende:**
> - **[VOM SLIDE]** = steht kurz als Stichwort auf der Folie (einfach draufzeigen / ablesen)
> - **[FREI]** = einfacher, flüssiger Satz aus dem Kopf (kein schweres Portugiesisch)

---

## Folie 1 (Capa) — Begrüßung & 4 Teile (~20–25 Sek.)
*(Alle 4 Teile stehen schon als Kästchen unten auf dem Deckblatt — du brauchst keine extra Roteiro-Folie!)*

- **[FREI]** *Olá a todos! Hoje vamos mostrar uma engine 3D em tempo real usando **raymarching**.*
  *(Hallo zusammen! Heute zeigen wir eine 3D-Echtzeit-Engine mit Raymarching.)*
- **[FREI]** *Nossa apresentação tem quatro partes:*
- **[VOM SLIDE – 4 Kästchen unten]**
  - *Eu começo com a **ideia geral e arquitetura**;*
  - *o(a) **[Name 2]** explica **SDFs e Sphere Tracing**;*
  - *o(a) **[Name 3]** fala sobre **fusão suave e iluminação**;*
  - *e o(a) **[Name 4]** fecha com **animação, velocidade e demo ao vivo**.*

---

## Folie 2 — Como um Computador Desenha em 3D? (~40 Sek.)
*(Zeig links → rechts → auf die 3 kurzen Kästchen unten)*

- **[FREI – Links]** *Normalmente, jogos e programas 3D representam objetos usando **malhas de triângulos** — com muitos dados de vértices e faces.*
  *(Normalerweise stellen 3D-Spiele/Programme Objekte mit Dreiecksnetzen dar — mit vielen Vertex- und Flächendaten.)*
- **[VOM SLIDE – Links unten]** *Isso funciona muito bem, mas fica **difícil fundir ou cortar** formas dinamicamente.*
  *(Das funktioniert sehr gut, aber es ist schwer, Formen dynamisch zu verschmelzen oder zu schneiden.)*
- **[FREI – Rechts]** *No nosso projeto, usamos **funções de distância**.*
- **[VOM SLIDE – Rechts]** *Em vez de guardar triângulos, cada objeto é só **uma regra matemática** — por exemplo, para a esfera: **distância até o centro menos o raio**.*
- **[VOM SLIDE – 3 Kästchen unten]** *A grande vantagem é tripla: **matemática simples**, muito **fácil de combinar** formas, e ideal para rodar **em paralelo na GPU**, um raio para cada pixel.*

---

## Folie 3 — A Ideia do Raymarching (~40 Sek.)
*(Folie ist dein Spickzettel: Frage oben → 1. Mede · 2. Avança · 3. Repete → Satz unten)*

- **[FREI]** *Para entender como o raymarching funciona, imagine **andar em uma sala escura** com um sensor mágico.*
- **[VOM SLIDE – Box oben]** *Esse sensor só responde uma pergunta: **"qual é a distância até o objeto mais próximo?"***
- **[VOM SLIDE – 1. Mede]** *Primeiro: ele mede e diz **"3 metros"**. Então sabemos que não existe nada perto.*
- **[VOM SLIDE – 2. Avança]** *Segundo: damos um passo seguro de **3 metros** para frente — **impossível bater em algo**.*
- **[VOM SLIDE – 3. Repete]** *Terceiro: **repetimos** até a distância ficar **quase zero** — pronto, **encostamos na superfície**!*
- **[VOM SLIDE – Satz unten]** *A GPU faz essa caminhada para **todos os pixels ao mesmo tempo**, dezenas de vezes por segundo.*

---

## Folie 4 — Por Dentro da Engine (~25–30 Sek.)
*(Zeig links auf CPU → Pfeil → rechts auf GPU → Übergabe)*

- **[FREI]** *Aqui vemos como dividimos o trabalho na nossa engine:*
- **[VOM SLIDE – CPU links]** *A **CPU** cuida da parte interativa: a **janela**, a **câmera** com o mouse, o **editor** e as **animações**.*
- **[VOM SLIDE – GPU rechts]** *A **GPU** faz o cálculo pesado: ela desenha apenas **1 triângulo** na tela inteira e roda o **raymarching em paralelo** para cada pixel.*
- **[FREI – Übergabe]** *Agora o(a) **[Name 2]** vai explicar como cada pixel lança o seu raio no mundo 3D.*

---

## Zeit-Check
- Folie 1: ~20–25s
- Folie 2: ~40s
- Folie 3: ~40s
- Folie 4: ~25–30s
- **Gesamt:** ca. **2 Min. 05–15 Sek.** — entspannt unter 3 Minuten, ohne Zeitdruck!
