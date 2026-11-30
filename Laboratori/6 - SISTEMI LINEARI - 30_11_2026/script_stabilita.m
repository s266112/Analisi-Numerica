% ==== ESERCIZIO PROPOSTO: stabilita' del MEG senza e con pivoting (slide 24-25) ====
clear; clc;

%% Parametri di input
epsilon = 1e-14;                              % Perturbazione (slide 25)
A = [1 1 -3; 2 2-epsilon 4; 1 9 4];           % Matrice del sistema (slide 25)
xvera = ones(3, 1);                           % Soluzione vera
b = A * xvera;                                % Termine noto

% Formato di stampa: una riga della matrice per volta, colonne allineate
fmt = @(M) [repmat('%24.15e ', 1, size(M, 2)), '\n'];

fprintf('cond(A) = %.4e\n', cond(A));

%% Punto a: LU senza pivoting (lugauss)
[L, U] = lugauss(A);                 % 1. Fattorizzo senza pivoting
y = L \ b;                           % 2. Sostituzione in avanti:  L y = b
x1 = U \ y;                          % 3. Sostituzione all'indietro: U x = y
err1 = norm(x1 - xvera) / norm(xvera);   % Errore relativo
res1 = norm(b - A*x1) / norm(b);         % Residuo relativo

fprintf('\n--- Punto a: LU senza pivoting ---\nL:\n');
fprintf(fmt(L), L');
fprintf('U:\n');
fprintf(fmt(U), U');
fprintf('A - L*U:\n');
fprintf(fmt(A - L*U), (A - L*U)');

%% Punto b: LU con pivoting parziale (lu di MATLAB)
[L2, U2, P] = lu(A);                 % 1. Fattorizzo con pivoting: P*A = L*U
y2 = L2 \ (P * b);                   % 2. Sostituzione in avanti:  L y = P b
x2 = U2 \ y2;                        % 3. Sostituzione all'indietro: U x = y
err2 = norm(x2 - xvera) / norm(xvera);   % Errore relativo
res2 = norm(b - A*x2) / norm(b);         % Residuo relativo

fprintf('\n--- Punto b: LU con pivoting ---\nP:\n');
fprintf('%4d %4d %4d\n', P');
fprintf('L:\n');
fprintf(fmt(L2), L2');
fprintf('U:\n');
fprintf(fmt(U2), U2');
fprintf('P*A - L*U:\n');
fprintf(fmt(P*A - L2*U2), (P*A - L2*U2)');

%% Riepilogo finale: confronto tra i due metodi
fprintf('\n%3s %24s %24s\n', 'i', 'x senza pivoting', 'x con pivoting');
fprintf('%3d %24.15f %24.15f\n', [(1:3)', x1, x2]');

fprintf('\n%-18s %14s %14s %14s %14s\n', 'Metodo', 'err. rel.', 'res. rel.', 'max abs(L)', 'max abs(U)');
fprintf('%-18s %14.4e %14.4e %14.4e %14.4e\n', 'senza pivoting', err1, res1, max(abs(L(:))),  max(abs(U(:))));
fprintf('%-18s %14.4e %14.4e %14.4e %14.4e\n', 'con pivoting',   err2, res2, max(abs(L2(:))), max(abs(U2(:))));

