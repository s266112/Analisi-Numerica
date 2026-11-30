% ==== ESEMPI: norme matriciali e numero di condizionamento (slide 4-5, 9) ====
clear; clc;

%% Parametri di input
A = [5 -4 2; 1 7 -6; 1 1 9];         % Matrice della slide 5 (norme)
B = [4 -1 2; 1 3 1; 0 -3 5];         % Matrice della slide 9 (condizionamento)

%% Slide 4-5: norme della matrice A
n1   = norm(A, 1);                   % 1. Norma 1: massima somma per colonne
ninf = norm(A, inf);                 % 2. Norma infinito: massima somma per righe
nfro = norm(A, 'fro');               % 3. Norma di Frobenius
n2   = norm(A);                      % 4. Norma 2 (default)
n2_teo = sqrt(max(eig(A' * A)));     % 5. Norma 2 con la formula della slide 4 (controllo)

fprintf('--- Slide 5: norme di A ---\n');
fprintf('%-28s %20s\n', 'Norma', 'Valore');
fprintf('%-28s %20.13f\n', 'norm(A,1)', n1);
fprintf('%-28s %20.13f\n', 'norm(A,inf)', ninf);
fprintf('%-28s %20.13f\n', 'norm(A,''fro'')', nfro);
fprintf('%-28s %20.13f\n', 'norm(A)', n2);
fprintf('%-28s %20.13f\n', 'sqrt(max(eig(A''*A)))', n2_teo);

%% Slide 9: numero di condizionamento di B nelle quattro norme
k2   = cond(B);                      % 1. Norma 2 (default)
k1   = cond(B, 1);                   % 2. Norma 1
kinf = cond(B, inf);                 % 3. Norma infinito
kfro = cond(B, 'fro');               % 4. Norma di Frobenius
Binv = inv(B);                       % 5. Inversa, per il controllo con la definizione

fprintf('\n--- Slide 9: condizionamento di B ---\n');
fprintf('%-10s %16s %26s\n', 'Norma', 'cond(B,p)', 'norm(B,p)*norm(inv(B),p)');
fprintf('%-10s %16.4f %26.4f\n', '2',   k2,   norm(B) * norm(Binv));
fprintf('%-10s %16.4f %26.4f\n', '1',   k1,   norm(B, 1) * norm(Binv, 1));
fprintf('%-10s %16.4f %26.4f\n', 'inf', kinf, norm(B, inf) * norm(Binv, inf));
fprintf('%-10s %16.4f %26.4f\n', 'fro', kfro, norm(B, 'fro') * norm(Binv, 'fro'));