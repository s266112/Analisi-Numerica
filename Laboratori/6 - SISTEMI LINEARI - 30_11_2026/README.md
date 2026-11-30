# 🧩 Laboratorio 6 — Sistemi lineari: condizionamento, fattorizzazione LU, stabilità

> 📚 Corso di **Analisi Numerica** — Laurea Triennale in Intelligenza Artificiale e Data Analytics, Università di Trieste (A.A. 2026–2027)

In questo laboratorio si studia **quanto ci si può fidare** della soluzione di un sistema lineare $A\mathbf{x} = \mathbf{b}$ calcolata al computer. Gli ingredienti sono due: il **condizionamento** della matrice, che dipende dal *problema* (matrici di Hilbert, di Vandermonde, potenze di una matrice), e la **stabilità** dell'algoritmo, che dipende dal *metodo* (eliminazione di Gauss con e senza pivoting). Si scrive anche una function per la **fattorizzazione LU**.

---

## 📂 Struttura della cartella

| File | Tipo | Descrizione |
|---|---|---|
| `lugauss.m` | ⚙️ function | Fattorizzazione $A = LU$ con l'eliminazione di Gauss senza pivoting (slide 22) |
| `script_norme.m` | 📜 script | Esempi (slide 4–5, 9): norme matriciali e numero di condizionamento nelle 4 norme |
| `script_hilb.m` | 📜 script | Esempio (slide 10–11): condizionamento delle matrici di Hilbert, n = 3…15 |
| `script_vandercond.m` | 📜 script | Esempio (slide 15–16): condizionamento delle matrici di Vandermonde, n = 3…10 |
| `script_solhilb.m` | 📜 script | Esercizio (slide 12–14): sistema con `hilb(12)`, errore e residuo relativo |
| `script_testlugauss.m` | 📜 script | Esercizio (slide 23): test di `lugauss` su un sistema 3×3 |
| `script_potenze.m` | 📜 script | Esercizio proposto (slide 17): sistemi con $A$, $A^2$, $A^3$ e autovalori |
| `script_stabilita.m` | 📜 script | Esercizio proposto (slide 24–25): LU senza e con pivoting, pivot $\approx 10^{-14}$ |
| `img/` | 🖼️ output | Grafici generati dagli script (usati in questo README) |

---

## 🧠 Un minimo di teoria

### 📏 Norme matriciali

| Norma | Definizione | MATLAB |
|---|---|---|
| 1 | massima somma per **colonne** dei valori assoluti | `norm(A,1)` |
| ∞ | massima somma per **righe** dei valori assoluti | `norm(A,inf)` |
| Frobenius | radice della somma dei quadrati di tutti gli elementi | `norm(A,'fro')` |
| 2 | $\sqrt{\rho(A^TA)}$ (radice del massimo autovalore di $A^TA$) | `norm(A)` |

### 🌡️ Condizionamento
Il **numero di condizionamento** $\kappa(A) = \lVert A \rVert \, \lVert A^{-1} \rVert \ge 1$ lega l'errore relativo sulla soluzione al residuo relativo (slide 8):

$$
\frac{\lVert x - \bar{x} \rVert}{\lVert \bar{x} \rVert} \;\le\; \kappa(A)\, \frac{\lVert b - A x \rVert}{\lVert b \rVert}
$$

Se $\kappa(A)$ è grande, **a residuo piccolo può corrispondere un errore grande**. Regola pratica: si perdono circa $\log_{10}\kappa(A)$ cifre significative sulle 16 disponibili; oltre $\kappa \approx 1/\varepsilon_{mach} \approx 4.5 \cdot 10^{15}$ non resta nessuna cifra affidabile.

Per una matrice **simmetrica definita positiva** (SDP), in norma 2:

$$
\kappa_2(A) = \frac{\lambda_{max}}{\lambda_{min}}, \qquad \kappa_2(A^p) = \kappa_2(A)^p
$$

### 🔺 Fattorizzazione LU e pivoting
L'eliminazione di Gauss scrive $A = LU$, con L triangolare inferiore (i moltiplicatori $\ell_{ik} = a_{ik}/a_{kk}$) e U triangolare superiore. Il sistema diventa due sistemi triangolari: $L\mathbf{y} = \mathbf{b}$ (sostituzione in avanti) e $U\mathbf{x} = \mathbf{y}$ (all'indietro).

Un **pivot piccolo** $a_{kk}$ produce moltiplicatori enormi e fa perdere accuratezza. Con il **pivoting parziale** si sceglie come pivot l'elemento di modulo massimo nella colonna: tutti i moltiplicatori sono $\le 1$ in modulo e l'algoritmo è **stabile**. In MATLAB `[L,U,P] = lu(A)` dà $PA = LU$, e si risolvono $L\mathbf{y} = P\mathbf{b}$ e $U\mathbf{x} = \mathbf{y}$.

> 💡 **Condizionamento ≠ stabilità.** Il condizionamento è una proprietà del **problema** (nessun algoritmo può fare meglio); la stabilità è una proprietà dell'**algoritmo** (un algoritmo instabile sbaglia anche su un problema "buono").

---

## ⚙️ La function

### `lugauss.m`

```matlab
[L, U] = lugauss(A)
```

| Input | Output |
|---|---|
| `A`: matrice quadrata n×n | `L`: triangolare inferiore con 1 sulla diagonale (moltiplicatori) |
| | `U`: triangolare superiore ottenuta dall'eliminazione |

Segue lo pseudocodice della slide 22, **senza pivoting**: se trova un pivot nullo si ferma con un messaggio di errore.

> ⚠️ Nello pseudocodice della slide 22 il ciclo su `j` parte da `k`: in aritmetica di macchina $a_{ik} - \frac{a_{ik}}{a_{kk}} a_{kk}$ può non dare esattamente 0 (ad esempio $(1/49) \cdot 49 = 0.9999999999999999$). Nella function il ciclo parte da `k+1` e lo zero sotto la diagonale viene messo "a mano".

### 🛠️ Comandi MATLAB usati

| Comando | Cosa fa |
|---|---|
| `norm(A,p)` | norma di A (`p` = 1, 2, `inf`, `'fro'`; default 2) |
| `cond(A,p)` | numero di condizionamento (default norma 2) |
| `hilb(n)` | matrice di Hilbert, $h_{ij} = 1/(i+j-1)$ |
| `vander(x)` | matrice di Vandermonde (in MATLAB con potenze **decrescenti**) |
| `[L,U,P] = lu(A)` | fattorizzazione LU con pivoting parziale, $PA = LU$ |
| `eig(A)` | autovalori |
| `issymmetric(A)` | controlla se $A = A^T$ |
| `A^p` | potenza di matrice ($A \cdot A \cdots$), diversa da `A.^p` |

---

## 📝 Esempi

### 1️⃣ Norme e condizionamento — `script_norme.m`

🎯 Calcolare le norme 1, ∞, di Frobenius e 2 della matrice della slide 5 e il condizionamento della matrice della slide 9 nelle quattro norme. *(slide 4–5, 9)*

$$
A = \begin{pmatrix} 5 & -4 & 2 \\ 1 & 7 & -6 \\ 1 & 1 & 9 \end{pmatrix}, \qquad
B = \begin{pmatrix} 4 & -1 & 2 \\ 1 & 3 & 1 \\ 0 & -3 & 5 \end{pmatrix}
$$

📊 **Risultati:**

| Norma di A | Valore |
|---|---|
| `norm(A,1)` | 17 |
| `norm(A,inf)` | 14 |
| `norm(A,'fro')` | 14.6287388383278 |
| `norm(A)` | 12.0560586095913 |
| `sqrt(max(eig(A'*A)))` | 12.0560586095913 |

| Norma | `cond(B,p)` | `norm(B,p)*norm(inv(B),p)` |
|---|---|---|
| 2 | 2.4249 | 2.4249 |
| 1 | 3.7183 | 3.7183 |
| ∞ | 3.1549 | 3.1549 |
| Frobenius | 3.8379 | 3.8379 |

💡 **Lezione.**
- La norma 1 è la somma della colonna 3 ($2+6+9 = 17$), la norma ∞ quella della riga 2 ($1+7+6 = 14$). La norma 2 coincide con $\sqrt{\rho(A^TA)}$, come dice la slide 4, ed è sempre $\le$ della norma di Frobenius.
- `cond` è proprio $\lVert B \rVert\,\lVert B^{-1} \rVert$. I valori cambiano con la norma, ma restano dello **stesso ordine di grandezza** e vicini a 1: B è **ben condizionata**.

> ℹ️ I controlli con `sqrt(max(eig(A'*A)))` e `norm(B,p)*norm(inv(B),p)` non sono nel PDF. Nella slide 5 `n s = 14` è un refuso per `ans = 14`.

---

### 2️⃣ Matrici di Hilbert — `script_hilb.m`

🎯 Calcolare il numero di condizionamento delle matrici di Hilbert $h_{ij} = \frac{1}{i+j-1}$ per n = 3…15. *(slide 10–11)*

📊 **Risultati:**

| n | `cond(hilb(n))` | |
|---|---|---|
| 3 | 5.2406e+02 | |
| 4 | 1.5514e+04 | |
| 5 | 4.7661e+05 | |
| 6 | 1.4951e+07 | |
| 7 | 4.7537e+08 | |
| 8 | 1.5258e+10 | |
| 9 | 4.9315e+11 | |
| 10 | 1.6025e+13 | |
| 11 | 5.2232e+14 | |
| 12 | 1.7086e+16 | ⚠️ sopra $1/\varepsilon_{mach} = 4.5036 \cdot 10^{15}$ |
| 13 | 6.8773e+17 | ⚠️ non affidabile |
| 14 | 4.2669e+17 | ⚠️ non affidabile |
| 15 | 4.5413e+17 | ⚠️ non affidabile |

💡 **Lezione.**
- 📈 **Crescita esponenziale:** fino a n = 12 i punti stanno su una retta in scala logaritmica; ogni ordine in più moltiplica il condizionamento per circa 30–35. Le righe di Hilbert sono quasi uguali tra loro, e la matrice è "quasi singolare".
- 🧱 **Saturazione:** da n = 12 il condizionamento supera $1/\varepsilon_{mach}$ e la matrice è **numericamente singolare**. Da n = 13 la curva si appiattisce attorno a $10^{17}$–$10^{18}$ e non è più monotona: non perché la matrice migliori, ma perché `cond` stesso non riesce più a calcolare $\kappa$. Per questo, nella slide 11, n = 13 ha un condizionamento più grande di n = 14 e 15, e da n = 12 in poi le cifre cambiano da una versione di MATLAB all'altra.

![Condizionamento delle matrici di Hilbert in scala semilogaritmica, con la soglia 1/eps](img/hilb.png)

---

### 3️⃣ Matrici di Vandermonde — `script_vandercond.m`

🎯 Calcolare il condizionamento delle matrici di Vandermonde costruite su n punti equispaziati in [1, 2] (`x = 1:1/(n-1):2`), per n = 3…10, e disegnarlo in scala semilogaritmica. *(slide 15–16)*

📊 **Risultati:**

| n | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|
| `cond(vander(x))` | 1.05e+02 | 1.98e+03 | 4.08e+04 | 8.90e+05 | 2.02e+07 | 4.69e+08 | 1.11e+10 | 2.68e+11 |

💡 **Lezione.**
- 📈 Anche qui la crescita è **esponenziale** (un fattore 19–24 per ogni punto in più), un po' più lenta di Hilbert: con n = 10 si perdono già circa 11 cifre su 16. Su [1, 2] le potenze $x^{n-1}, \dots, x, 1$ hanno andamenti sempre più simili, e le colonne della matrice diventano quasi parallele.
- 🔗 La matrice di Vandermonde è quella dell'**interpolazione polinomiale**: interpolare con grado alto su punti equispaziati è un problema mal condizionato (un motivo in più per i risultati pessimi dell'interpolante nel Lab 4).

> ℹ️ La slide 15 definisce $V_{ij} = x_i^{\,j-1}$ (potenze crescenti), mentre `vander` di MATLAB usa potenze **decrescenti** ($V_{ij} = x_i^{\,n-j}$). Le colonne sono solo in ordine inverso: il condizionamento in norma 2 è identico. Nella slide 16 l'asse y è etichettato `log(cond(A))`, ma `semilogy` disegna `cond(A)` in scala logaritmica.

![Condizionamento della matrice di Vandermonde in scala semilogaritmica](img/vandercond.png)

---

## 📝 Esercizi

### 4️⃣ Sistema con la matrice di Hilbert di ordine 12 — `script_solhilb.m`

> 🎯 **Esercizio.** Si generi la matrice di Hilbert H di ordine 12 e si risolva il sistema lineare $H\mathbf{x} = \mathbf{b}$, in cui b corrisponde alla soluzione vera $\mathbf{x} = [1, \dots, 1]^T$. Si visualizzino il numero di condizionamento di H e l'errore e il residuo relativo. *(slide 12)*

📊 **Risultati:**

| Quantità | Nostro risultato | Slide 14 |
|---|---|---|
| Condizionamento $\kappa_2(H)$ | 1.709e+16 | 1.680e+16 |
| Errore relativo | 1.662e-01 | 1.641e-01 |
| Residuo relativo | 1.346e-16 | 1.166e-16 |
| Stima $\kappa_2(H) \cdot$ residuo | 2.300 | – |

MATLAB dà il warning `Matrix is close to singular or badly scaled. Results may be inaccurate. RCOND = 2.609829e-17`.

| i | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `x(i)` | 1.0000 | 1.0000 | 0.9999 | 1.0019 | 0.9862 | 1.0604 | 0.8319 | **1.3040** | **0.6439** | 1.2607 | 0.8917 | 1.0195 |
| `abs(x(i) - 1)` | 3.5e-08 | 4.4e-06 | 1.4e-04 | 1.9e-03 | 1.4e-02 | 6.0e-02 | 1.7e-01 | 3.0e-01 | 3.6e-01 | 2.6e-01 | 1.1e-01 | 2.0e-02 |

💡 **Lezione** (i commenti della slide 14, con i nostri numeri).
- 🔍 **Residuo piccolissimo, errore enorme:** il residuo relativo (1.3e-16) è circa la precisione di macchina, mentre l'errore relativo (1.7e-1) è **15 ordini di grandezza più grande**. La soluzione soddisfa le equazioni quasi perfettamente, eppure alcune componenti sono sbagliate del 36%.
- 🌡️ **La colpa è del condizionamento, non di Gauss:** con $\kappa \approx 1.7 \cdot 10^{16}$ la stima della slide 8 permette un errore fino a $\kappa \cdot \text{res} = 2.3$, e il nostro 0.166 la rispetta. Gli arrotondamenti (anche solo nel memorizzare H e b) vengono amplificati di $10^{16}$ volte.
- 〰️ **Le componenti:** le prime sono quasi esatte, l'errore è massimo nelle componenti 8–9 e da x(5) in poi cambia segno a ogni componente. L'errore sta quasi tutto nella direzione che H "schiaccia" di più (il vettore singolare del valore singolare minimo): per questo $H(x - \bar{x}) \approx 0$ e il residuo resta piccolo.
- ⚠️ **Il warning va preso sul serio:** `RCOND` ≈ 2.6e-17 è una stima di $1/\kappa$ sotto `eps`, quindi i risultati possono essere del tutto inaffidabili.

> ℹ️ La stima $\kappa \cdot$ residuo e la tabella delle componenti non sono nel PDF.

---

### 5️⃣ Test della function `lugauss` — `script_testlugauss.m`

> 🎯 **Esercizio.** Si scriva uno script che, definita la matrice A e il termine noto $\mathbf{b} = (3\ 4\ 3)^T$, risolva il sistema $A\mathbf{x} = \mathbf{b}$ (soluzione vera $\mathbf{x} = (1\ 1\ 1)^T$), richiamando la function `lugauss` e risolvendo i due sistemi triangolari con il comando `\` di MATLAB. *(slide 23)*

$$
A = \begin{pmatrix} 2 & 1 & 0 \\ 1 & 2 & 1 \\ 0 & 1 & 2 \end{pmatrix}
= \underbrace{\begin{pmatrix} 1 & 0 & 0 \\ 0.5 & 1 & 0 \\ 0 & 0.6667 & 1 \end{pmatrix}}_{L}
\underbrace{\begin{pmatrix} 2 & 1 & 0 \\ 0 & 1.5 & 1 \\ 0 & 0 & 1.3333 \end{pmatrix}}_{U}
$$

📊 **Risultati:**

| i | y (da $L\mathbf{y} = \mathbf{b}$) | x (da $U\mathbf{x} = \mathbf{y}$) |
|---|---|---|
| 1 | 3.000000000000000 | 1.000000000000000 |
| 2 | 2.500000000000000 | 1.000000000000000 |
| 3 | 1.333333333333333 | 1.000000000000000 |

| Controllo | Valore |
|---|---|
| `norm(A - L*U)` | 0 |
| Errore relativo | 0 |
| Residuo relativo | 0 |
| `norm(x_lugauss - x_backslash)` | 0 |

💡 **Lezione.** `lugauss` funziona: $A = LU$ esattamente e la soluzione coincide con quella di `A\b`. Lo zero esatto è una fortuna dei numeri "comodi": $y_3$ e $u_{33}$ sono stati arrotondati allo stesso numero di macchina ($\approx 4/3$), quindi $x_3 = 1$ esatto. Qui A è ben condizionata ($\kappa_2 \approx 5.8$) e i pivot (2, 1.5, 1.33) non sono piccoli: **Gauss senza pivoting va benissimo**. Con dati generici ci si aspettano errori dell'ordine di `eps`.

---

### 6️⃣ Potenze di una matrice SDP — `script_potenze.m`

$$
A = \begin{pmatrix} 15 & 6 & 8 & 11 \\ 6 & 6 & 5 & 3 \\ 8 & 5 & 7 & 6 \\ 11 & 3 & 6 & 9 \end{pmatrix}
$$

> ❓ **Domanda.** Si risolvano i sistemi $A_1\mathbf{x} = \mathbf{b}_1$, $A_2\mathbf{x} = \mathbf{b}_2$, $A_3\mathbf{x} = \mathbf{b}_3$, dove $A_i = A^i$ e $\mathbf{b}_i = A_i \cdot \text{ones}(4,1)$. Si visualizzi il vettore soluzione di ogni sistema con 14 cifre decimali significative. Si spieghino i risultati ottenuti.
> *Suggerimento:* si calcolino con `eig` gli autovalori di $A_i$; per una matrice simmetrica definita positiva (si verifichi che A lo è) $K(A) = \lambda_{max}/\lambda_{min}$, e se $\lambda \in \sigma(A)$ allora $\lambda^p \in \sigma(A^p)$. *(slide 17)*

📊 **Risultati:**

A è simmetrica e i suoi autovalori sono tutti positivi, quindi è **SDP**:

| | $\lambda_1$ | $\lambda_2$ | $\lambda_3$ | $\lambda_4$ |
|---|---|---|---|---|
| Autovalori di A | 4.7379e-03 | 1.4392 | 4.7624 | 30.7936 |

Soluzioni con 14 cifre decimali (la soluzione vera è sempre $(1,1,1,1)^T$):

| i | x con A | x con $A^2$ | x con $A^3$ |
|---|---|---|---|
| 1 | 0.99999999999999 | 1.00000000068727 | 1.00000277015944 |
| 2 | 1.00000000000001 | 0.99999999942416 | 0.99999767901441 |
| 3 | 1.00000000000000 | 1.00000000042477 | 1.00000171205236 |
| 4 | 1.00000000000001 | 0.99999999906828 | 0.99999624456619 |

| p | `cond(A^p)` | $\lambda_{max}/\lambda_{min}$ | $K(A)^p$ | Errore relativo | Residuo relativo |
|---|---|---|---|---|---|
| 1 | 6.4994e+03 | 6.4994e+03 | 6.4994e+03 | 8.1692e-15 | 5.9907e-17 |
| 2 | 4.2242e+07 | 4.2242e+07 | 4.2242e+07 | 6.8052e-10 | 1.0789e-16 |
| 3 | 2.7455e+11 | 2.7454e+11 | 2.7455e+11 | 2.7430e-06 | 0 |

💬 **Risposta.**

📉 **La soluzione peggiora a ogni potenza:** con A ha circa 14 cifre corrette, con $A^2$ circa 9, con $A^3$ circa 5. L'errore relativo passa da $10^{-15}$ a $10^{-10}$ a $10^{-6}$.

🌡️ **Il motivo è il condizionamento, che si eleva alla potenza.** A è SDP, quindi $\kappa_2(A) = \lambda_{max}/\lambda_{min} = 30.79/0.004738 \approx 6.5 \cdot 10^3$. Gli autovalori di $A^p$ sono $\lambda^p$, quindi

$$
\kappa_2(A^p) = \left(\frac{\lambda_{max}}{\lambda_{min}}\right)^p = \kappa_2(A)^p
$$

e infatti `cond(A^p)` coincide con $K(A)^p$: $6.5 \cdot 10^3 \to 4.2 \cdot 10^7 \to 2.7 \cdot 10^{11}$. A ogni potenza il condizionamento si moltiplica per circa 6500 e l'errore cresce di un fattore simile. Le cifre corrette sono circa $16 - \log_{10}\kappa$: 12, 8 e 5, in accordo con quelle osservate. La causa è $\lambda_{min} = 0.0047$: piccolo, e alla terza diventa circa $10^{-7}$.

✅ **Non è colpa dell'algoritmo:** i residui sono tutti dell'ordine di `eps` o nulli, cioè Gauss con pivoting risolve "bene" le equazioni; l'errore lo decide $\kappa$, come per Hilbert.

〰️ **Due dettagli nei numeri:**
- in $A^2$ e $A^3$ gli errori hanno lo stesso segno alterno (+, −, +, −): l'errore sta lungo l'autovettore di $\lambda_{min}$, la direzione che $A^p$ "schiaccia" di più;
- per p = 3, $\lambda_{max}/\lambda_{min}$ calcolato con `eig` differisce da `cond` nella 5ª cifra, perché $\lambda_{min}(A^3) \approx 10^{-7}$ è calcolato con un errore assoluto di circa $\varepsilon \cdot \lambda_{max} \approx 10^{-12}$: anche gli autovalori risentono del condizionamento.

💡 **Lezione:** moltiplicare una matrice per sé stessa **peggiora il condizionamento** (per esempio, le equazioni normali $A^TA\mathbf{x} = A^T\mathbf{b}$ dei minimi quadrati hanno $\kappa(A^TA) = \kappa(A)^2$).

---

### 7️⃣ Stabilità del MEG: senza e con pivoting — `script_stabilita.m`

$$
A = \begin{pmatrix} 1 & 1 & -3 \\ 2 & 2-\varepsilon & 4 \\ 1 & 9 & 4 \end{pmatrix}, \qquad \varepsilon = 10^{-14}, \qquad \mathbf{b} = A\bar{\mathbf{x}}, \quad \bar{\mathbf{x}} = (1\ 1\ 1)^T
$$

> ❓ **Domanda.** Una volta risolto il sistema e ricavata la soluzione approssimata x, si calcoli il residuo relativo $\frac{\lVert b - Ax \rVert}{\lVert b \rVert}$ e l'errore relativo $\frac{\lVert x - \bar{x} \rVert}{\lVert \bar{x} \rVert}$, commentando i risultati ottenuti. Si ripetano gli stessi passi utilizzando poi la fattorizzazione LU con pivot fornita dalla function `[L,U,P] = lu(A)`. *(slide 25)*

📊 **Risultati:** $\kappa_2(A) = 5.7752$ (problema **ben condizionato**).

| | Senza pivoting (`lugauss`) | Con pivoting (`lu`) |
|---|---|---|
| Secondo pivot | $u_{22} = -9.99 \cdot 10^{-15}$ | 8 |
| x | (1.1111, 0.8889, 1.0000) | (1, 1, 1) |
| Errore relativo | **9.0722e-02** | 0 |
| Residuo relativo | **5.5021e-02** | 0 |
| `max(abs(L(:)))` | **8.0064e+14** | 1 |
| `max(abs(U(:)))` | **8.0064e+15** | 8 |
| Warning | `RCOND = 1.248003e-30` su `U\y` | nessuno |

Con il pivoting `lu` prende le righe nell'ordine 2, 3, 1 ($P$ = `[0 1 0; 0 0 1; 1 0 0]`) e $PA - LU$ ha un solo elemento non nullo, $-4.4 \cdot 10^{-16}$.

💬 **Risposta.**

❌ **Senza pivoting la soluzione è sbagliata del 9%**, con un residuo del 5.5%. **Con il pivoting è esatta.**

🌡️ **Il problema è ben condizionato** ($\kappa(A) = 5.8$): un errore del 9% non viene dai dati ma dall'**algoritmo**. Gauss senza pivoting è **instabile**.

🔍 **Da dove viene l'errore:**
- **pivot minuscolo:** dopo il primo passo il secondo pivot è $u_{22} = -\varepsilon \approx -10^{-14}$. Dividere per lui produce $\ell_{32} \approx -8 \cdot 10^{14}$ e $u_{33} \approx 8 \cdot 10^{15}$: è la "crescita eccessiva degli elementi di U" della slide 24;
- **fattore U malcondizionato:** da una A ben condizionata la fattorizzazione produce una U con $\kappa \approx 10^{30}$ (il warning con `RCOND = 1.25e-30`). Risolvere $U\mathbf{x} = \mathbf{y}$ diventa un problema malcondizionato anche se quello di partenza non lo era;
- **cancellazione:** per $x_2$ si calcola $(y_2 - 10x_3)/u_{22}$ con $y_2 \approx 10 - 10^{-14}$. La sottrazione $y_2 - 10$ dà un numero di circa $10^{-14}$ con poche cifre corrette (vicino a 10 i numeri di macchina distano circa $1.8 \cdot 10^{-15}$); dividendo per $u_{22}$ si ottiene $x_2 = 0.8889$, e l'errore si propaga a $x_1 = 1.1111$.

⚠️ **`A - L*U = 0` è ingannevole:** senza pivoting il prodotto sembra ridare A esattamente, eppure la soluzione è sbagliata. Il controllo è calcolato in aritmetica di macchina con numeri da $10^{15}$ (errore assoluto dell'ordine di 1), quindi lo "0" non garantisce niente.

✅ **Il pivoting risolve tutto:** `lu` scambia le righe e usa come pivot 2 e poi 8, mai $\varepsilon$. Tutti i moltiplicatori sono $\le 1$ in modulo (`max(abs(L(:)))` = 1) e U ha elementi della stessa grandezza di A.

💡 **Lezione:** un **pivot piccolo** non blocca Gauss come un pivot nullo, ma può distruggere l'accuratezza anche su un problema ben condizionato. Il **pivoting parziale** rende l'algoritmo stabile: per questo `\` e `lu` di MATLAB lo usano sempre.

---

## 🎯 Concetti chiave da ricordare

- 🌡️ Il **numero di condizionamento** $\kappa(A) = \lVert A \rVert\,\lVert A^{-1} \rVert$ misura quanto gli errori sui dati vengono amplificati sulla soluzione: si perdono circa $\log_{10}\kappa$ cifre su 16.
- 🔍 **Residuo piccolo non vuol dire errore piccolo**: vale $\text{errore} \le \kappa \cdot \text{residuo}$, e con $\kappa \approx 10^{16}$ il residuo non dice nulla (Hilbert di ordine 12).
- 📈 Matrici di **Hilbert** e di **Vandermonde** hanno condizionamento che cresce **esponenzialmente** con n; oltre $1/\varepsilon_{mach}$ anche `cond` smette di essere affidabile.
- 🔢 Per una matrice SDP $\kappa_2 = \lambda_{max}/\lambda_{min}$ e $\kappa_2(A^p) = \kappa_2(A)^p$: le potenze peggiorano il condizionamento.
- 🔺 La fattorizzazione **LU** trasforma un sistema in due sistemi triangolari, facili da risolvere.
- ⚖️ **Condizionamento ≠ stabilità**: il primo dipende dal problema, la seconda dall'algoritmo. Gauss **senza pivoting** è instabile (pivot piccoli → moltiplicatori enormi), **con pivoting parziale** è stabile.

---

## ▶️ Come eseguire

1. Apri MATLAB e imposta questa cartella come **Current Folder** (serve anche per trovare `lugauss.m`)
2. Lancia uno script dalla Command Window, ad esempio:

```matlab
>> script_norme
>> script_hilb
>> script_vandercond
>> script_solhilb
>> script_testlugauss
>> script_potenze
>> script_stabilita
```

Ogni script stampa i risultati in colonne nella Command Window 📊; `script_hilb` e `script_vandercond` aprono anche il grafico e lo salvano in `img/`. `script_solhilb` e `script_stabilita` mostrano un warning di MATLAB: è voluto, fa parte dell'esercizio ⚠️.