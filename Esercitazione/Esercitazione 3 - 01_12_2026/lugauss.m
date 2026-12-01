function [L, U] = lugauss(A)

    % LUGAUSS: Calcolo la fattorizzazione LU di A con il metodo di
    %          eliminazione di Gauss, senza pivoting.

    % INPUT:
    %   A     : matrice quadrata da fattorizzare

    % OUTPUT:
    %   L     : matrice triangolare inferiore con 1 sulla diagonale
    %           (contiene i moltiplicatori l_ik)
    %   U     : matrice triangolare superiore
    % ------------------------------------------------------------------------


    % Inizializzo le variabili
    L = [];                     % Fattore L (vuoto in caso di errore)
    U = [];                     % Fattore U (vuoto in caso di errore)
    [n, m] = size(A);           % Dimensioni della matrice

    % Controllo che la matrice sia quadrata
    if n ~= m
        disp('Errore: la matrice A deve essere quadrata');
        return
    end

    % Inizializzo i fattori
    L = eye(n);                 % Parto dall'identità: la diagonale di L vale 1
    U = A;                      % Lavoro su una copia di A, che diventa U

    % Eliminazione di Gauss
    for k = 1:n-1

        % Controllo che il pivot non sia nullo
        if U(k, k) == 0
            disp('Errore: pivot nullo, la fattorizzazione LU senza pivoting non esiste');
            L = [];
            U = [];
            return
        end

        for i = k+1:n

            % 1. Calcolo il moltiplicatore e lo salvo in L
            lik = U(i, k) / U(k, k);
            L(i, k) = lik;

            % 2. Sottraggo alla riga i la riga k moltiplicata per lik
            for j = k:n
                U(i, j) = U(i, j) - lik * U(k, j);
            end
        end
    end

end




