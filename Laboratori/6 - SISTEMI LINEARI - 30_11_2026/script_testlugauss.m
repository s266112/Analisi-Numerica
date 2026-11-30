% ==== ESERCIZIO: test della function lugauss (slide 23) ====
clear; clc;

%% Parametri di input
A = [2 1 0; 1 2 1; 0 1 2];           % Matrice del sistema (slide 23)
b = [3; 4; 3];                       % Termine noto (slide 23)
xvera = [1; 1; 1];                   % Soluzione vera (slide 23)

% Formato di stampa: una riga della matrice per volta, colonne allineate
fmt = @(M) [repmat('%10.4f ', 1, size(M, 2)), '\n'];

fprintf('Controllo: b = A*xvera? %d  (1 = si, 0 = no)\n', isequal(b, A*xvera));

%% Fattorizzazione LU con lugauss
[L, U] = lugauss(A);                 % 1. Calcolo i fattori L e U (senza pivoting)
fprintf('\nL:\n');
fprintf(fmt(L), L');
fprintf('\nU:\n');
fprintf(fmt(U), U');
fprintf('\nnorm(A - L*U) = %e\n', norm(A - L*U));

%% Risoluzione dei due sistemi triangolari
y = L \ b;                           % 1. Sostituzione in avanti:  L y = b
x = U \ y;                           % 2. Sostituzione all'indietro: U x = y

fprintf('\n%5s %22s %22s\n', 'i', 'y', 'x');
fprintf('%5d %22.15f %22.15f\n', [(1:length(x))', y, x]');

%% Errore, residuo e confronto con A\b (non nel PDF)
err_rel = norm(x - xvera) / norm(xvera);   % Errore relativo
res_rel = norm(b - A*x) / norm(b);         % Residuo relativo
x_bs = A \ b;                              % Soluzione con backslash

fprintf('\n%-30s %12.3e\n', 'Errore relativo (lugauss)', err_rel);
fprintf('%-30s %12.3e\n', 'Residuo relativo (lugauss)', res_rel);
fprintf('%-30s %12.3e\n', 'norm(x_lugauss - x_backslash)', norm(x - x_bs));