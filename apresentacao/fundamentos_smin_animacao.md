# Fundamentos: smooth min e animações (cola para a Parte 4)

Versão resumida de `docs/05-smooth-min.md` e `docs/06-animacao.md`, com o código correspondente
em `shaders/raymarch.frag` (smin) e `src/scene.cpp` (`animationOffset`).

---

## 1. Por que `min` é a união
A SDF `f(p)` dá a distância com sinal até a superfície: `> 0` fora, `= 0` na superfície, `< 0` dentro.
Para dois objetos com distâncias `a = f_A(p)` e `b = f_B(p)`:

| operação | SDF | ideia |
|---|---|---|
| união A ∪ B | `min(a, b)` | estou dentro da união se estou dentro de algum dos dois: o menor é negativo |
| interseção A ∩ B | `max(a, b)` | dentro dos dois: o maior é negativo |
| subtração A − B | `max(a, −b)` | interseção com o "fora de B" (`−b` troca dentro e fora) |

**Problema:** onde `a = b`, o `min` troca bruscamente de objeto. A função tem um bico (derivada
descontínua) e aparece uma **aresta viva** na junção.

## 2. Smooth minimum (versão polinomial quadrática)
```glsl
float smin(float a, float b, float k) {
    if (k == 0) return min(a, b);
    float h = max(k - abs(a - b), 0.0) / k;   // 1 no meio da fusão, 0 fora dela
    return min(a, b) - h * h * k / 4.0;
}
```

**Leitura da fórmula:**
- `k` é a **largura da região de transição** (em unidades de distância).
- Se `|a − b| ≥ k` (um objeto está bem mais perto que o outro): `h = 0` e `smin = min`. Longe da junção, nada muda.
- Se `|a − b| < k`: subtraímos uma correção `h²·k/4 ≥ 0`. Ela é **máxima em `a = b`** (`h = 1`), onde vale `k/4`.
- Essa "sobra" negativa é o que **preenche o vão** entre os objetos e cria a ponte.

### De onde vem (dedução em 4 linhas)
1. Com `x = a − b`: `min(a, b) = b + min(x, 0)`. Basta suavizar `m(x) = min(x, 0)`, que tem bico em `x = 0`.
2. Somamos uma correção só em `[−k, k]`: `c(x) = −α (k − |x|)²`. A raiz dupla em `|x| = k` garante que
   valor **e** derivada sejam zero nas bordas, então a junção com o `min` é suave (C¹).
3. Em `x = 0`, a derivada de `min(x, 0)` salta de 1 para 0. Para ela ficar contínua:
   `1 − 2αk = 2αk ⇒ α = 1/(4k)`.
4. Logo `c = −(k − |x|)²/(4k) = −h²·k/4`, com `h = (k − |x|)/k`.

### Por que o sphere tracing continua seguro
As derivadas parciais `∂smin/∂a` e `∂smin/∂b` estão entre 0 e 1 e **somam 1**. O gradiente do smin é
então uma média ponderada de `∇a` e `∇b`, que têm norma ≤ 1, e portanto também tem norma ≤ 1
(a função continua **1-Lipschitz**). O smin nunca superestima a distância, então o passo nunca
atravessa a superfície. Ele **subestima** perto da junção: por isso o heatmap fica mais quente na região de fusão.

### Exemplos numéricos (k = 0,6)
| a | b | \|a − b\| | h | correção h²k/4 | smin |
|---|---|---|---|---|---|
| 1,0 | 0,2 | 0,8 | 0 | 0 | 0,2 (= min) |
| 0,5 | 0,2 | 0,3 | 0,5 | 0,0375 | 0,1625 |
| 0,1 | 0,1 | 0 | 1 | 0,15 | **−0,05** (dentro: ponte!) |

### Quando a ponte aparece: `g < k/2`
Duas superfícies separadas por um vão `g`. No ponto médio, `a = b = g/2` e `h = 1`:
```
smin = g/2 − k/4 < 0   ⟺   g < k/2
```
Esse é o critério para "as formas se juntaram". Na Dança, `k = 0,6`, então a ponte surge quando o vão fica menor que **0,3**.

### smax: recorte e interseção suaves
`max(a, b) = −min(−a, −b)`, então `smax(a, b, k) = −smin(−a, −b, k)`.
- Subtração suave: `smax(d, −d_i, k)` (borda do buraco arredondada).
- Interseção suave: `smax(d, d_i, k)`.

### Mistura de cor
O peso de cada objeto é a derivada parcial do smin em relação a ele. Com `x = a − b`, os dois trechos
viram a mesma reta:
```
w_b = clamp(0,5 + (a − b)/(2k), 0, 1)        cor = mix(cor_a, cor_b, w_b)
```
- Em `a = b`: metade de cada cor. Nas bordas da fusão (`a − b = ±k`): 0 ou 1.
- No código é `sminBlend(d, di, k)`: `d` é o acumulado e `di` o objeto novo.

### A cena como cadeia
```
d = +∞
para cada objeto i:  d = operação_i(d, d_i, k_i)     (união: smin · subtração/interseção: smax)
d = min(d, chão)                                    (min comum: objetos não se fundem no chão)
```
A **ordem importa**: a subtração só cava o que já foi acumulado acima dela na lista. O `k` de cada
objeto controla como **ele** se funde com o que veio antes.

---

## 3. Animações
### Onde acontecem
Tudo na **CPU**, a cada quadro: `p(t) = p₀ + Δ(t)`. A posição nova é enviada como uniform; o shader
não sabe que existe animação.

**Tempo:** não é o relógio, é um acumulador: `t ← t + Δt_quadro · velocidade` (só se não estiver
pausado). Assim, pausar (Espaço) e mudar a velocidade não causam saltos.

**Parâmetros:** `ω` = velocidade angular (rad/s, período `T = 2π/ω`), `A` = amplitude, `φ` = fase.
Ângulo: `θ(t) = ωt + φ`.

### Órbita: movimento circular uniforme
```
Δ(t) = (A cos θ, 0, A sin θ)
```
- `‖Δ‖ = A` sempre (`cos² + sin² = 1`): circunferência de raio `A` no plano xz.
- Velocidade de módulo constante `Aω`, tangente ao círculo. Aceleração `−ω²Δ`: centrípeta.

### Oscilação: movimento harmônico simples (MHS)
```
Δ(t) = A · (d / ‖d‖) · sin θ
```
- Vai e volta ao longo da direção `d`, até `A` de cada lado. É a **projeção da órbita** num eixo.
- `d` é normalizado: `d` diz *para onde*, `A` diz *quanto*. Se `‖d‖ = 0`, o deslocamento é zero (evita NaN).
- Velocidade `Aω cos θ`: máxima no centro, nula nos extremos.
- **Oposição de fase:** com `φ = π`, `sin(θ + π) = −sin θ`. Na Dança as duas esferas laterais (em x = ±1,4)
  se movem espelhadas, chegando ao núcleo ao mesmo tempo.

### Quique: uma parábola por ciclo
```
u = θ/2π − ⌊θ/2π⌋ ∈ [0, 1)      (fração do ciclo)
Δ_y(t) = 4A · u(1 − u)
```
- `u = 0` ou `1`: no chão; `u = 1/2`: topo, altura `A`.
- `d²Δ_y/du² = −8A` é constante: **aceleração constante = gravidade**. Em tempo: `g = 8A/T²`.
  Na Dança (`A = 1,5`, `ω = 3`, `T ≈ 2,09 s`): `g ≈ 2,7`, um quique "lunar".
- `x − ⌊x⌋` fica em `[0, 1)` mesmo para θ negativo (o `fmod` daria valor negativo).
- No contato a velocidade inverte de uma vez (colisão elástica). O smin entre a gota e a poça disfarça esse "bico".

### Giro: rotação contínua
```
ângulo_y(t) = ângulo_y₀ + giro · t        (graus/s)
```
A rotação vira a matriz `R = Rz · Ry · Rx`. No shader o ponto é levado para o espaço do objeto com
`q = Rᵀ (p − pos)`: girar o objeto equivale a girar o espaço ao contrário, e `Rᵀ = R⁻¹` porque `R` é ortogonal.

### Números da Dança (para responder perguntas)
| objeto | movimento | parâmetros |
|---|---|---|
| núcleo roxo (r = 0,6) | parado | — |
| esferas laterais (r = 0,4, k = 0,6) | oscilação em x | `A = 0,9`, `ω = 1,5` (`T ≈ 4,2 s`), fases 0 e π |
| satélite verde (r = 0,22, k = 0,5) | órbita | `A = 1,3`, `ω = 1` |
| gota (r = 0,3, k = 0,4) | quique | `A = 1,5`, `ω = 3` |
| caixa amarela | giro | 45°/s |

O vão entre cada esfera lateral e o núcleo vai de ~1,3 até negativo (sobreposição), cruzando o limite
`k/2 = 0,3` duas vezes por ciclo: a ponte se forma e se rompe sozinha.

---

## Perguntas prováveis (respostas curtas)
- **"Por que não usar só `min`?"** Ele cria aresta viva; o smin dá a junção suave com um único parâmetro e custa quase o mesmo.
- **"O smin não estraga o sphere tracing?"** Não: continua 1-Lipschitz, só subestima a distância na junção (passos menores, mais custo, nunca erro).
- **"Por que a animação é na CPU?"** São poucas contas por objeto por quadro; no shader seriam repetidas para cada pixel e cada passo do raio.
- **"Por que um acumulador de tempo?"** Para pausar e mudar a velocidade sem o objeto teletransportar.
- **"Como o culling não muda a imagem?"** A esfera envolvente dá um limite inferior da distância. Se ele já é maior que o `d` atual mais `k`, o objeto não pode afetar o resultado (nem pela fusão), então pular é exato.
