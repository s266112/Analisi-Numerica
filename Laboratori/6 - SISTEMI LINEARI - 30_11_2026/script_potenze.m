% ==== ESERCIZIO PROPOSTO: sistemi con le potenze di A, condizionamento e autovalori (slide 17) ====
clear; clc;

%% Parametri di input
A = [15 6 8 11; 6 6 5 3; 8 5 7 6; 11 3 6 9];   % Matrice della slide 17
pmax = 3;                                     % Potenze A^1, A^2, A^3
n = size(A, 1);                               % Ordine della matrice
xvera = ones(n, 1);                           % Soluzione vera

%% Punto preliminare: verifico che A sia simmetrica definita positiva
lambda = eig(A);                     % Autovalori di A (in ordine crescente)
fprintf('A simmetrica? %d  (1 = si, 0 = no)\n', issymmetric(A));
fprintf('Autovalori di A:\n');
fprintf('%22.14e\n', lambda);
fprintf('Tutti positivi? %d  ->  A e'' SDP\n', all(lambda > 0));
kA = max(lambda) / min(lambda);      % K(A) = lambda_max / lambda_min
fprintf('lambda_max / lambda_min = %.4e,  cond(A) = %.4e\n', kA, cond(A));

%% Punti 1-2: risolvo i sistemi A^p x = b_p
X = zeros(n, pmax);                  % Soluzioni (una colonna per ogni potenza)
kappa = zeros(pmax, 1);              % cond(A^p) calcolato da MATLAB
kappa_eig = zeros(pmax, 1);          % lambda_max / lambda_min di A^p
err_rel = zeros(pmax, 1);            % Errori relativi
res_rel = zeros(pmax, 1);            % Residui relativi
for p = 1:pmax
    Ap = A^p;                        % 1. Potenza di matrice A^p
    bp = Ap * xvera;                 % 2. Termine noto b_p = A^p * ones(n,1)
    X(:, p) = Ap \ bp;               % 3. Risolvo il sistema
    lp = eig(Ap);                    % 4. Autovalori di A^p
    kappa(p) = cond(Ap);
    kappa_eig(p) = max(lp) / min(lp);
    err_rel(p) = norm(X(:, p) - xvera) / norm(xvera);
    res_rel(p) = norm(bp - Ap * X(:, p)) / norm(bp);
end

fprintf('\n--- Punto 2: soluzioni con 14 cifre decimali ---\n');
fprintf('%3s %20s %20s %20s\n', 'i', 'x (A)', 'x (A^2)', 'x (A^3)');
fprintf('%3d %20.14f %20.14f %20.14f\n', [(1:n)', X]');

%% Punto 3: riepilogo per spiegare i risultati
fprintf('\n--- Punto 3: condizionamento ed errori ---\n');
fprintf('%3s %13s %13s %13s %13s %13s\n', 'p', 'cond(A^p)', 'lmax/lmin', 'K(A)^p', 'err. rel.', 'res. rel.');
fprintf('%3d %13.4e %13.4e %13.4e %13.4e %13.4e\n', ...
    [(1:pmax)', kappa, kappa_eig, kA.^(1:pmax)', err_rel, res_rel]');