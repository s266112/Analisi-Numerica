# 🧮 Esercitazione 3 – Fattorizzazione LU e pivoting 🔀

🎯 **Obiettivo:** risolvere un sistema lineare con la **fattorizzazione LU**, prima **senza pivoting** (function scritta da me) e poi **con pivoting parziale** (`lu`), e capire perché residuo ed errore cambiano così tanto. Il sistema è costruito su una **matrice di Hilbert 8×8 modificata** in modo da avere un pivot quasi nullo 😈.

---

## 🗂️ Struttura del progetto

```
📁 Esercitazione3/
├── 🔧 lugauss.m           → fattorizzazione LU senza pivoting (MEG)
├── ▶️ scriptlu.m          → punti a–g: sistema, soluzione con e senza pivoting, residuo, errore, figura
├── 📄 scriptlu.txt        → tutte le tabelle dei risultati
├── 🖼️ img/                → la figura in .png (creata dallo script)
├── 📝 Relazione_3.docx / Relazione_3.pdf
└── 📖 README.md
```

---

## ▶️ Come si esegue

Apri MATLAB nella cartella del progetto e scrivi nella **Command Window**:

```matlab
>> scriptlu     % Figura 1 → scriptlu.txt
```

🧪 Per provare la function da sola:

```matlab
>> [L, U] = lugauss([2 1 1; 4 3 3; 8 7 9])      % → L = [1 0 0; 2 1 0; 4 3 1],  U = [2 1 1; 0 1 1; 0 0 2]
>> A = hilb(5); [L, U] = lugauss(A);
>> norm(L*U - A)                                % → ≈ 4.5e-17 (zero di macchina)
>> [L, U] = lugauss(ones(2,3))                  % → errore: matrice non quadrata, L = U = []
>> [L, U] = lugauss([0 1; 1 1])                 % → errore: pivot nullo, L = U = []
```

---

## 🔧 La function

| Function | Chiamata | Output / note |
|---|---|---|
| 🧩 `lugauss` | `[L, U] = lugauss(A)` | `L` = triangolare inferiore con **1 sulla diagonale** e i moltiplicatori l_ik sotto; `U` = triangolare superiore. Segue lo pseudocodice del MEG con tre cicli k, i, j. **Nessun pivoting**. Restituisce `[]` e un messaggio se `A` non è quadrata o se un pivot è esattamente 0. |

---

## 📐 Formule

✏️ **Passo k del MEG:**

$$l_{ik}=\frac{a_{ik}^{(k)}}{a_{kk}^{(k)}},\qquad a_{ij}^{(k+1)}=a_{ij}^{(k)}-l_{ik}\,a_{kj}^{(k)}$$

✏️ **Fattorizzazione e sistemi triangolari:**

$$A=LU,\qquad Ly=b,\qquad Ux=y$$

✏️ **Pivoting parziale:**

$$|a_{sk}^{(k)}|=\max_{k\le i\le n}|a_{ik}^{(k)}|\quad\Rightarrow\quad |l_{ik}|\le 1,\qquad PA=LU,\qquad Ly=Pb,\quad Ux=y$$

✏️ **Matrice del problema** (Hilbert modificata, ε = 10⁻¹²):

$$h_{ij}=\frac{1}{i+j-1},\qquad a_{21}=2a_{11},\qquad a_{22}=2a_{12}-\varepsilon$$

✏️ **Minore di ordine 2 quasi nullo:**

$$\det\begin{pmatrix}1&\frac{1}{2}\\2&1-\varepsilon\end{pmatrix}=-\varepsilon$$

✏️ **Residuo ed errore relativi** (norma 2, soluzione esatta x = (1, …, 1)ᵀ):

$$r_{rel}=\frac{\|b-A\bar{x}\|_2}{\|b\|_2},\qquad e_{rel}=\frac{\|x-\bar{x}\|_2}{\|x\|_2}$$

✏️ **Condizionamento:**

$$\kappa_2(A)=\|A\|_2\,\|A^{-1}\|_2,\qquad e_{rel}\le\kappa_2(A)\,r_{rel}$$

---

## 📊 Risultati (`scriptlu.txt`)

### 🧱 Matrice e condizionamento

| Grandezza | Valore |
|---|---|
| a₂₁ | 2.000000000000000 |
| a₂₂ | 0.999999999999000 |
| κ₂(A) | **7.5846e+09** 😬 |
| eps | 2.2204e−16 |

### 📈 Crescita degli elementi

| | Senza pivoting 🔴 | Con pivoting 🔵 |
|---|---|---|
| Pivot u₂₂ | **−9.9998e−13** 💥 | — |
| max\|a_ij\| | 2.0000e+00 | 2.0000e+00 |
| max\|l_ij\| | **8.3335e+10** 💥 | 1.0000e+00 ✅ |
| max\|u_ij\| | **3.4723e+10** 💥 | 2.0000e+00 ✅ |

### 🔢 Soluzione calcolata

| i | x̄ᵢ senza pivoting 🔴 | x̄ᵢ con pivoting 🔵 |
|---|---|---|
| 1 | 1.069629441398225 | 1.000000000022718 |
| 2 | 0.844731875208171 | 0.999999999948962 |
| 3 | −0.899205938032016 | 0.999999993161920 |
| 4 | 0.120902660146750 | 1.000000061057879 |
| 5 | 26.590813988322665 | 0.999999792926293 |
| 6 | −39.164690644727337 | 1.000000335740037 |
| 7 | 14.475391053141593 | 0.999999738444260 |
| 8 | 5.093952376217461 | 1.000000078726921 |

In scala semilogaritmica l'errore per componente senza pivoting 🔴 sta tra 7e−2 e 40, quello con pivoting 🔵 tra 2e−11 e 3e−7: le due curve sono separate da **7–9 ordini di grandezza**, e in entrambi i casi gli errori più grandi sono sulle componenti 5–7.

![Figura 1 – Errore per componente con e senza pivoting](img/hilb.png)

### ⚖️ Confronto finale

| Metodo | r_rel | e_rel | κ₂(A)·r_rel |
|---|---|---|---|
| 🔴 Senza pivoting | 1.9452e−05 | **1.7574e+01** 💥 | 1.4753e+05 |
| 🔵 Con pivoting | **1.9608e−16** ✅ | 1.7102e−07 | 1.4872e−06 |

---

## 🔬 Comportamento osservato vs teoria

| Domanda | Osservato | Perché |
|---|---|---|
| 1️⃣ Residuo senza pivoting ≠ eps | r_rel = 1.9e−5 ≈ 10¹¹ · eps | pivot u₂₂ ≈ −ε ⇒ moltiplicatori ~10¹⁰ che amplificano gli errori di arrotondamento: eps · max\|l_ij\| ≈ 1.9e−5 ✔️ → MEG **instabile** |
| 2️⃣ Residuo con pivoting | r_rel = 2.0e−16 ≈ eps | \|l_ik\| ≤ 1, max\|u_ij\| = 2 come A ⇒ niente crescita degli elementi → MEG **stabile** |
| 3️⃣ Errore con pivoting ≫ eps | e_rel = 1.7e−7 ≈ 10⁹ · eps | A **malcondizionata**: κ₂(A) = 7.6e9 ≫ 10³. Vale e_rel ≤ κ₂(A)·r_rel = 1.5e−6 ✔️. Il pivoting non cambia κ₂(A) |

✔️ La stima e_rel ≤ κ₂(A)·r_rel vale in **tutti e due** i casi.
✔️ Con il pivoting l'errore migliora di circa **8 ordini di grandezza** (17.6 → 1.7e−7).

---

## 💡 Note e trucchi importanti

- 🧷 **`epsilon` e non `eps`** per la perturbazione: chiamarla `eps` nasconde la function `eps` di MATLAB, che serve per stampare la precisione di macchina.
- 🔇 **Warning spento** solo su `x1 = U1 \ y1` (`MATLAB:nearlySingularMatrix`, RCOND ≈ 1.9e−23): U senza pivoting è quasi singolare, ed è proprio l'effetto da studiare. Viene riacceso subito dopo.
- 🔀 **Con pivoting si risolve `L y = P b`**, non `L y = b`: `lu` restituisce la LU di **PA**.
- 🎲 **Cifre di x̄ senza pivoting non riproducibili**: il calcolo è instabile, quindi su un'altra macchina le cifre cambiano. L'ordine di grandezza di residuo ed errore no.
- 🔢 Il pivot vale −9.9998e−13 e non esattamente −1e−12: è l'arrotondamento di 1 − 10⁻¹².
- 🖨️ **Stampa doppia** con `for out = [1 fid]`: 1 = Command Window, `fid` = file `.txt`. Il vettore x̄ a video usa `format long` + `disp` (come chiede la consegna), su file `fprintf`.
- 📉 Nella figura nessun errore per componente è esattamente 0, quindi in `semilogy` si vedono tutti i punti.
- 🖼️ La figura in `img/` viene salvata da un blocco in fondo allo script, con `exportgraphics`.

---

## 🏁 Conclusioni in breve

- 💥 **Senza pivoting** un solo pivot piccolo (≈ 10⁻¹²) fa esplodere i moltiplicatori → residuo 1.9e−5, errore 17.6: soluzione inutilizzabile.
- ✅ **Con pivoting parziale** i moltiplicatori restano ≤ 1 → residuo alla precisione di macchina.
- 😬 Ma l'**errore resta 1.7e−7** perché κ₂(A) ≈ 7.6e9: il pivoting rende stabile l'algoritmo, non cambia il condizionamento del problema.
- 🎯 **Residuo piccolo ≠ errore piccolo** quando la matrice è malcondizionata.

---

✨ Fine! 🎉