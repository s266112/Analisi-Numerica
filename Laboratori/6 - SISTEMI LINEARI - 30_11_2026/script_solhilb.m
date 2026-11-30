% ==== ESERCIZIO: sistema lineare con la matrice di Hilbert di ordine 12 (slide 12-14) ====
clear; clc;

%% Parametri di input
n = 12;                              % Ordine della matrice di Hilbert (slide 12)
xvera = ones(n, 1);                  % Soluzione vera x = [1, ..., 1]'

%% Costruisco il sistema e lo risolvo
H = hilb(n);                         % 1. Matrice di Hilbert di ordine n
kappa = cond(H);                     % 2. Numero di condizionamento in norma 2
b = H * xvera;                       % 3. Termine noto corrispondente alla soluzione vera
x = H \ b;                           % 4. Risolvo con Gauss con pivoting (MATLAB da' un warning)

%% Errore e residuo relativi
err_rel = norm(x - xvera) / norm(xvera);   % Errore relativo sulla soluzione
res_rel = norm(b - H*x) / norm(b);         % Residuo relativo
stima = kappa * res_rel;                   % Stima dell'errore (slide 8, non nel PDF)

fprintf('\n%-28s %12.3e\n', 'Condizionamento K_2(H)', kappa);
fprintf('%-28s %12.3e\n', 'Errore relativo', err_rel);
fprintf('%-28s %12.3e\n', 'Residuo relativo', res_rel);
fprintf('%-28s %12.3e\n', 'Stima K_2(H) * residuo', stima);

%% Componenti della soluzione calcolata (non nel PDF)
fprintf('\n%5s %22s %16s\n', 'i', 'x(i)', 'abs(x(i) - 1)');
fprintf('%5d %22.15f %16.3e\n', [(1:n)', x, abs(x - xvera)]');