function [L, U] = lugauss(A)
% LUGAUSS: Calcolo la fattorizzazione A = LU con l'eliminazione di Gauss senza pivoting.
%
% Input:
%   A : matrice quadrata n x n
%
% Output:
%   L : matrice triangolare inferiore con 1 sulla diagonale (moltiplicatori)
%   U : matrice triangolare superiore ottenuta dall'eliminazione

% Inizializzo le variabili
[n, m] = size(A);                    % Dimensioni di A
L = eye(n);                          % L parte dall'identita' (1 sulla diagonale)
U = A;                               % U parte da A e viene trasformata passo per passo

% Controllo che A sia quadrata
if n ~= m
    disp('Errore: la matrice A non e'' quadrata');
    L = []; U = [];
    return
end

for k = 1:n-1
    % 1. Controllo il pivot (divisione per zero)
    if U(k, k) == 0
        fprintf('Errore: pivot nullo al passo k = %d, serve il pivoting\n', k);
        L = []; U = [];
        return
    end
    for i = k+1:n
        % 2. Calcolo il moltiplicatore e lo salvo in L
        L(i, k) = U(i, k) / U(k, k);
        % 3. Aggiorno la riga i: R_i <- R_i - l_ik * R_k
        for j = k+1:n
            U(i, j) = U(i, j) - L(i, k) * U(k, j);
        end
        U(i, k) = 0;                 % Zero esatto (evito residui di arrotondamento)
    end
end

end