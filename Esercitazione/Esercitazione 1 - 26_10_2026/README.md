# 🧮 Esercitazione 1 – Equazioni non lineari 🔍

🎯 **Obiettivo:** implementare e confrontare tre metodi iterativi per risolvere equazioni non lineari, cioè **Punto Fisso**, **Secanti variabili** e **Steffensen**. Prima provo Steffensen su una funzione di test, poi uso tutti e tre i metodi sull'equazione di **Colebrook-White** 🌊 per calcolare il fattore di frizione in un tubo.

---

## 🗂️ Struttura del progetto

```
📁 Esercitazione1/
├── 🔧 pfisso.m                → metodo di punto fisso
├── 🔧 secvariabile.m          → metodo delle secanti variabili
├── 🔧 steffensen.m            → metodo di Steffensen
├── ▶️ script_steffensen.m     → test di Steffensen su f(x) = x·eˣ − 1
├── ▶️ script_colebrook.m      → punti a–e: Colebrook-White con i 3 metodi
├── 📄 risultati_colebrook.txt
├── 📄 stima_convergenza.txt
├── 🖼️ img/                    → le 5 figure in .png (create dagli script)
├── 📝 Relazione.docx / Relazione.pdf
└── 📖 README.md
```

---

## ▶️ Come si esegue

Apri MATLAB nella cartella del progetto e scrivi nella **Command Window**:

```matlab
>> script_colebrook      % Figure 1, 2, 3  → risultati_colebrook.txt, stima_convergenza.txt
>> script_steffensen     % Figure 4, 5
```

🧪 Per provare le function da sole:

```matlab
>> [x, it] = pfisso(@(x) cos(x), 1, 1e-8, 100);              x(end), it   % → 0.7391, 46
>> [x, sc, it] = secvariabile(@(x) x.^2 - 2, 1.5, 1e-12, 50); x(end), it   % → 1.4142, 6
>> [x, sc, it] = steffensen(@(x) x.^2 - 2, 1.5, 1e-12, 50);   x(end), it   % → 1.4142, 5
```

---

## 🔧 Le function

| Function | Chiamata | Output / note |
|---|---|---|
| 🔁 `pfisso` | `[xvec, iter, scarti] = pfisso(g, x0, toll, maxit)` | ⚠️ `iter` è il **secondo** output, non il terzo. `xvec` contiene anche `x0`. |
| 📐 `secvariabile` | `[xvec, scarti, iter] = secvariabile(f, x0, toll, itmax)` | Se `x0` è scalare, il secondo punto è `x0 + 0.01`; se è un vettore, usa `x0(1)` e `x0(2)`. Si ferma se il denominatore è 0. |
| ⚡ `steffensen` | `[xv, scartiv, iter] = steffensen(f, x0, toll, nmax)` | Si ferma se `f(x) == 0` (radice esatta) o se `g(x) == 0` (divisione per zero). |

🛑 Tutte usano lo stesso **test d'arresto** sullo scarto assoluto, e avvisano se raggiungono il numero massimo di iterazioni senza convergenza.

---

## 📐 Formule

✏️ **Test d'arresto sullo scarto:**

$$|x_{k+1}-x_k|\le \text{toll}$$

✏️ **Metodo di Steffensen** (Newton senza derivata, con passo $h=f(x_n)$):

$$x_{n+1}=x_n-\frac{f(x_n)}{g(x_n)},\qquad g(x_n)=\frac{f\big(x_n+f(x_n)\big)-f(x_n)}{f(x_n)}$$

✏️ **Equazione di Colebrook-White:**

$$\frac{1}{\sqrt{x}}=-2\log_{10}\left(\frac{e}{3.51\,d}+\frac{2.52}{N_R\sqrt{x}}\right)$$

✏️ **Funzione di iterazione** per il punto fisso:

$$g(x)=\frac{1}{4\left[\log_{10}\left(\dfrac{e}{3.51\,d}+\dfrac{2.52}{N_R\sqrt{x}}\right)\right]^2}$$

✏️ **Stima di ordine e costante asintotica** (con $e_k=|x_k-\alpha|$ e $\alpha$ da `fzero`):

$$p\approx\frac{\log(e_{k+1}/e_k)}{\log(e_k/e_{k-1})},\qquad C\approx\frac{e_{k+1}}{e_k^{\,p}}$$

✏️ **Costanti teoriche:**

$$\text{Punto fisso: } C=|g'(\alpha)|\qquad\qquad \text{Steffensen: } C=\left|\frac{f''(\alpha)}{2f'(\alpha)}\big(1+f'(\alpha)\big)\right|$$

---

## 📊 Risultati

### 🌊 Colebrook-White (`script_colebrook` → `risultati_colebrook.txt`, `stima_convergenza.txt`)

⚙️ Caso test: `e = 1e-2`, `d = 0.20`, `NR = 1e4`, `TOL = 1e-7`

La funzione è decrescente e attraversa l'asse x una sola volta, vicino a **x ≈ 0.075**.

![Figura 1 – Localizzazione dello zero](img/fig1_localizzazione.png)

La funzione di iterazione g(x) è quasi piatta vicino alla radice, quindi |g'| è molto minore di 1 e il punto fisso converge.

![Figura 2 – g(x) e bisettrice](img/fig2_puntofisso.png)

| Metodo | x0 | Radice | Iterazioni | Ultimo scarto |
|---|---|---|---|---|
| 🔁 Punto Fisso | 0.07 | 0.07553655368855 | 4 | 1.7867e−08 |
| 📐 Secanti | 0.07 | 0.07553655394566 | 4 | 2.6405e−08 |
| ⚡ Steffensen | 0.0755 | 0.07553655394282 | 3 | 2.2442e−11 |

In scala semilogaritmica il punto fisso scende su una retta (convergenza lineare), mentre secanti e Steffensen scendono su curve sempre più ripide.

![Figura 3 – Profili di convergenza](img/fig3_convergenza.png)

| Metodo | p | C | Errore finale |
|---|---|---|---|
| 🔁 Punto Fisso | 1.0000 | 0.0144 | 2.5427e−10 |
| 📐 Secanti | 1.5188 | 0.9187 | 2.8390e−12 |
| ⚡ Steffensen | 1.9999 | 232.2059 | 1.3878e−17 |

### 🧪 Test di Steffensen (`script_steffensen`)

⚙️ `f(x) = x·eˣ − 1`, `x0 = 0.5`, `toll = 1e-10`

La funzione è crescente e si annulla una sola volta, vicino a **x ≈ 0.57**.

![Figura 4 – Funzione di test](img/fig4_test_funzione.png)

Gli scarti scendono sempre più in fretta: a ogni iterazione le cifre corrette circa raddoppiano.

![Figura 5 – Convergenza di Steffensen sul test](img/fig5_test_convergenza.png)

| Radice | Iterazioni | p | C |
|---|---|---|---|
| 0.567143290409784 | 5 | 1.9999 | 3.0773 |

---

## 🔬 Comportamento osservato vs teoria

| Metodo | p osservato | p teorico | C osservata | C teorica | Commento |
|---|---|---|---|---|---|
| 🔁 Punto Fisso | 1.0000 | 1 ✅ | 0.0144 | \|g'(α)\| = 0.0144 ✅ | g'(α) < 0 → le iterate **oscillano** attorno ad α |
| 📐 Secanti | 1.5188 | 1.618 🟡 | 0.9187 | non confrontabile | poche iterazioni → regime asintotico non raggiunto |
| ⚡ Steffensen (Colebrook) | 1.9999 | 2 ✅ | 232.2 | ≈ 232.6 ✅ | accordo ottimo |
| ⚡ Steffensen (test) | 1.9999 | 2 ✅ | 3.0773 | ≈ 3.08 ✅ | accordo ottimo |

✔️ Il punto fisso qui è veloce come le secanti (4 iterazioni), perché C è piccolissima.
✔️ La C delle secanti dipende molto dal p stimato: con 1.52 invece di 1.618 non si può confrontare.

---

## 💡 Note e trucchi importanti

- 🛠️ **Come ho ricavato g(x):** isolo la radice → `1/√x = −2·log10(…)`, inverto → `√x = 1/(−2·log10(…))`, elevo al quadrato → `x = g(x)`. Il quadrato non dà problemi perché il log10 è negativo.
- ⚠️ **Steffensen è delicatissimo con x0:** valuta f nel punto `x + f(x)`, che va lontano se f(x0) non è piccolo.

  | x0 | x0 + f(x0) | Risultato |
  |---|---|---|
  | 0.07 | ≈ 0.21 | ❌ diverge |
  | 0.074 – 0.076 | vicino alla radice | ✅ converge |
  | 0.08 | **< 0** 💥 | ❌ √x non definita |

- ♾️ **Errore nullo → p = Inf:** se l'ultima iterata coincide con `fzero`, `log(0) = −Inf`. Per questo nel test uso solo gli errori non nulli: `ez = e(e > 0);`
- 🎯 **Steffensen su Colebrook:** per stimare p uso le **prime** iterazioni, perché l'errore finale (1.39e−17) è già alla precisione di macchina.
- 📏 `ylim([-1.6 7])` nella figura 1, altrimenti MATLAB taglia la curva.
- 🔢 Numeri di figura tutti diversi (1–5), così gli script non si sovrascrivono le figure.
- 🖼️ Le figure in `img/` vengono salvate da un blocco in fondo a ogni script, con `exportgraphics`.

---

## 🏁 Conclusioni in breve

- ⚡ **Steffensen**: il più veloce (convergenza quadratica), ma serve un x0 vicinissimo alla radice e ogni iterazione costa 2 valutazioni di f.
- 📐 **Secanti**: il compromesso migliore, superlineare, 1 valutazione di f per iterazione e robusto.
- 🔁 **Punto fisso**: il più semplice e lineare, ma qui rapido lo stesso perché |g'(α)| ≈ 0.0144.
- 🎯 Tutti e tre trovano la stessa radice: **α ≈ 0.0755365539**.

---

✨ Fine! 🎉