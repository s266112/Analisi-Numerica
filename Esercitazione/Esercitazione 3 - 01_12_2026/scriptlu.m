% SCRIPTLU: Risolvo il sistema Ax = b, con A matrice di Hilbert di ordine 8
%           modificata, usando la fattorizzazione LU senza pivoting
%           (lugauss) e con pivoting parziale (lu). Confronto residuo
%           relativo ed errore relativo nei due casi.
% ------------------------------------------------------------------------

clear; clc;

% --- Parametri di input ---
n = 8;                        % Ordine della matrice di Hilbert
epsilon = 1e-12;              % Perturbazione su A(2,2)

% Apro il file di output
fid = fopen('scriptlu.txt', 'w');


% --- Punto a: definizione della matrice A ---

% 1. Costruisco la matrice di Hilbert di ordine n
A = hilb(n);

% 2. Modifico i primi due elementi della seconda riga
A(2, 1) = 2 * A(1, 1);
A(2, 2) = 2 * A(1, 2) - epsilon;

% Stampo gli elementi modificati (a video e su file)
for out = [1 fid]
    fprintf(out, '\nPUNTO A: MATRICE DI HILBERT MODIFICATA (n = %d)\n', n);
    fprintf(out, '%s\n', repmat('-', 1, 40));
    fprintf(out, '%-15s %22.15f\n', 'A(1,1)', A(1, 1));
    fprintf(out, '%-15s %22.15f\n', 'A(1,2)', A(1, 2));
    fprintf(out, '%-15s %22.15f\n', 'A(2,1)', A(2, 1));
    fprintf(out, '%-15s %22.15f\n', 'A(2,2)', A(2, 2));
    fprintf(out, '%s\n', repmat('-', 1, 40));
end


% --- Punto b: definizione del termine noto ---

% 1. Definisco la soluzione esatta (tutte le componenti pari a 1)
xex = ones(n, 1);

% 2. Calcolo il termine noto in modo che Ax = b abbia soluzione xex
b = A * xex;

% Stampo il termine noto (a video e su file)
for out = [1 fid]
    fprintf(out, '\nPUNTO B: TERMINE NOTO b = A * ones(n,1)\n');
    fprintf(out, '%s\n', repmat('-', 1, 40));
    fprintf(out, '%-15s %22s\n', 'i', 'b(i)');
    fprintf(out, '%s\n', repmat('-', 1, 40));
    for i = 1:n
        fprintf(out, '%-15d %22.15f\n', i, b(i));
    end
    fprintf(out, '%s\n', repmat('-', 1, 40));
end


% --- Punto c: soluzione con la LU senza pivoting (lugauss) ---

% 1. Calcolo la fattorizzazione LU senza pivoting
[L1, U1] = lugauss(A);

% 2. Risolvo il sistema triangolare inferiore L*y = b
y1 = L1 \ b;

% 3. Risolvo il sistema triangolare superiore U*x = y
%    (spengo il warning di U quasi singolare: è l'effetto che voglio studiare)
warning('off', 'MATLAB:nearlySingularMatrix');
x1 = U1 \ y1;
warning('on', 'MATLAB:nearlySingularMatrix');

% Stampo il pivot e la crescita degli elementi (a video e su file)
for out = [1 fid]
    fprintf(out, '\nPUNTO C: FATTORIZZAZIONE LU SENZA PIVOTING\n');
    fprintf(out, '%s\n', repmat('-', 1, 40));
    fprintf(out, '%-15s %22.4e\n', 'U(2,2)',   U1(2, 2));
    fprintf(out, '%-15s %22.4e\n', 'max|A|',   max(abs(A(:))));
    fprintf(out, '%-15s %22.4e\n', 'max|L|',   max(abs(L1(:))));
    fprintf(out, '%-15s %22.4e\n', 'max|U|',   max(abs(U1(:))));
    fprintf(out, '%s\n', repmat('-', 1, 40));
end


% --- Punto d: visualizzo la soluzione senza pivoting ---

% 1. Mostro a video il vettore soluzione con tutte le cifre
format long
disp('Soluzione x calcolata con la LU senza pivoting:');
disp(x1);
format short

% 2. Salvo il vettore soluzione sul file
fprintf(fid, '\nPUNTO D: SOLUZIONE CON LU SENZA PIVOTING\n');
fprintf(fid, '%s\n', repmat('-', 1, 40));
fprintf(fid, '%-15s %22s\n', 'i', 'x(i)');
fprintf(fid, '%s\n', repmat('-', 1, 40));
for i = 1:n
    fprintf(fid, '%-15d %22.15f\n', i, x1(i));
end
fprintf(fid, '%s\n', repmat('-', 1, 40));


% --- Punto e: residuo relativo ed errore relativo (senza pivoting) ---

% 1. Calcolo il residuo relativo in norma euclidea
rrel1 = norm(b - A * x1) / norm(b);

% 2. Calcolo l'errore relativo in norma euclidea
erel1 = norm(xex - x1) / norm(xex);


% --- Punto f: stampa di residuo ed errore (senza pivoting) ---

for out = [1 fid]
    fprintf(out, '\nPUNTO F: RESIDUO ED ERRORE RELATIVI (LU SENZA PIVOTING)\n');
    fprintf(out, '%s\n', repmat('-', 1, 40));
    fprintf(out, '%-15s %22.4e\n', 'r_rel', rrel1);
    fprintf(out, '%-15s %22.4e\n', 'e_rel', erel1);
    fprintf(out, '%s\n', repmat('-', 1, 40));
end


% --- Punto g: ripeto i punti c-f con la LU con pivoting parziale ---

% 1. Calcolo la fattorizzazione LU con pivoting parziale: P*A = L*U
[L2, U2, P] = lu(A);

% 2. Risolvo il sistema triangolare inferiore L*y = P*b
y2 = L2 \ (P * b);

% 3. Risolvo il sistema triangolare superiore U*x = y
x2 = U2 \ y2;

% 4. Mostro a video il vettore soluzione con tutte le cifre
format long
disp('Soluzione x calcolata con la LU con pivoting parziale:');
disp(x2);
format short

% 5. Calcolo residuo relativo ed errore relativo in norma euclidea
rrel2 = norm(b - A * x2) / norm(b);
erel2 = norm(xex - x2) / norm(xex);

% Salvo il vettore soluzione sul file
fprintf(fid, '\nPUNTO G: SOLUZIONE CON LU CON PIVOTING PARZIALE\n');
fprintf(fid, '%s\n', repmat('-', 1, 40));
fprintf(fid, '%-15s %22s\n', 'i', 'x(i)');
fprintf(fid, '%s\n', repmat('-', 1, 40));
for i = 1:n
    fprintf(fid, '%-15d %22.15f\n', i, x2(i));
end
fprintf(fid, '%s\n', repmat('-', 1, 40));

% Stampo crescita degli elementi, residuo ed errore (a video e su file)
for out = [1 fid]
    fprintf(out, '\nPUNTO G: RESIDUO ED ERRORE RELATIVI (LU CON PIVOTING)\n');
    fprintf(out, '%s\n', repmat('-', 1, 40));
    fprintf(out, '%-15s %22.4e\n', 'max|L|', max(abs(L2(:))));
    fprintf(out, '%-15s %22.4e\n', 'max|U|', max(abs(U2(:))));
    fprintf(out, '%-15s %22.4e\n', 'r_rel',  rrel2);
    fprintf(out, '%-15s %22.4e\n', 'e_rel',  erel2);
    fprintf(out, '%s\n', repmat('-', 1, 40));
end

% --- Confronto finale e condizionamento di A ---

% 1. Calcolo il numero di condizionamento di A in norma euclidea
KA = cond(A);

% 2. Calcolo la stima teorica dell'errore: e_rel <= K(A) * r_rel
stima1 = KA * rrel1;            % Stima senza pivoting
stima2 = KA * rrel2;            % Stima con pivoting

% Stampo condizionamento e tabella di confronto (a video e su file)
for out = [1 fid]
    fprintf(out, '\nCONDIZIONAMENTO DI A\n');
    fprintf(out, '%s\n', repmat('-', 1, 40));
    fprintf(out, '%-15s %22.4e\n', 'K(A)',       KA);
    fprintf(out, '%-15s %22.4e\n', 'eps',        eps);
    fprintf(out, '%s\n', repmat('-', 1, 40));

    fprintf(out, '\nCONFRONTO TRA I DUE METODI\n');
    fprintf(out, '%s\n', repmat('-', 1, 63));
    fprintf(out, '%-15s %15s %15s %15s\n', 'Metodo', 'r_rel', 'e_rel', 'K(A)*r_rel');
    fprintf(out, '%s\n', repmat('-', 1, 63));
    fprintf(out, '%-15s %15.4e %15.4e %15.4e\n', 'Senza pivoting', rrel1, erel1, stima1);
    fprintf(out, '%-15s %15.4e %15.4e %15.4e\n', 'Con pivoting',   rrel2, erel2, stima2);
    fprintf(out, '%s\n', repmat('-', 1, 63));
end

% --- Grafico: errore per componente con e senza pivoting ---

% Calcolo l'errore assoluto su ogni componente
err1 = abs(x1 - xex);           % Errori per componente, senza pivoting
err2 = abs(x2 - xex);           % Errori per componente, con pivoting

figure(1);
    % 1. Disegno gli errori per componente dei due metodi
    semilogy(1:n, err1, 'rs-', 'LineWidth', 1.5, 'MarkerSize', 7); hold on;
    semilogy(1:n, err2, 'bo-', 'LineWidth', 1.5, 'MarkerSize', 7);

    % 2. Aggiungo titolo, etichette, legenda e griglia
    title('Errore per componente |x_i - 1| con e senza pivoting');
    xlabel('componente i');
    ylabel('|x_i - 1|');
    legend('LU senza pivoting', 'LU con pivoting parziale', 'Location', 'east');
    xticks(1:n);
    xlim([0.5, n + 0.5]);
    ylim([1e-12, 1e2]);
    grid on;
    hold off;

    
    % --- Salvataggio del grafico per il README ---

    % 1. Costruisco il percorso della cartella img accanto allo script
    cartella = fullfile(fileparts(mfilename('fullpath')), 'img');

    % 2. Creo la cartella se non esiste
    if ~exist(cartella, 'dir')
        mkdir(cartella);
    end

    % 3. Salvo la figura 1 come immagine
    exportgraphics(figure(1), fullfile(cartella, 'hilb.png'), 'Resolution', 150);




% --- Chiusura file ---
fclose(fid);

