% ---- Definizione della funzione e dell'intervallo ----

f = @(x) x .* exp(x) - 1;   % Funzione da risolvere
a = 0;                      % Estremo inferiore per il grafico
b = 1;                      % Estremo superiore per il grafico

% --- Parametri di input ---
toll = 1e-10;   % Tolleranza
nmax = 50;      % Numero massimo di iterazioni
x0 = 0.5;       % Punto iniziale


% --- Grafico della funzione ---
figure(4);
fplot(f, [a b], 'b-', 'LineWidth', 1.5);
hold on;
plot([a b], [0 0], 'k-');   % Disegno l'asse x
hold off;
title('Funzione f(x) = x \cdot e^x - 1');
xlabel('asse x');
ylabel('asse y');
grid on;                   % Aggiungo la griglia 


% --- Chiamata alla function steffensen ---
[xv, scartiv, iter] = steffensen(f, x0, toll, nmax);


% --- Stampa a video dei risultati ---
fprintf('\n--- METODO DI STEFFENSEN ---\n');
fprintf('Radice trovata: %10.15f\n', xv(end));
fprintf('Numero di iterazioni: %d\n\n', iter);


% --- Grafico del profilo di convergenza ---
figure(5);
semilogy(1:iter, abs(scartiv), 'm-*', 'LineWidth', 1.5);
title('Profilo di convergenza del metodo di Steffensen');
xlabel('Iterazioni');
ylabel('Scarto assoluto');
grid on;


% --- Stima dell'ordine di convergenza e costante asintotica ---

% 1. Calcolo la radice "esatta" con fzero per avere l'errore vero
alpha = fzero(f, x0); 

% 2. Calcolo gli errori e_k = |x_k - alpha|
e = abs(xv - alpha);

% 3. Stima di p e C
ez = e(e > 0);

if length(ez) >= 3
    % Formula per l'ordine di convergenza p basata sugli ERRORI
    p_stimato = log(ez(end) / ez(end-1)) / log(ez(end-1) / ez(end-2));

    % Formula per la costante asintotica C
    C_stimato = ez(end) / (ez(end-1) ^ p_stimato);

    % Stampo tutto
    fprintf('--- STIMA SPERIMENTALE ---\n');
    fprintf('Ordine di convergenza (p): %.4f\n', p_stimato);
    fprintf('Costante asintotica (C):  %.4f\n', C_stimato);
else
    fprintf('Iterazioni insufficienti per stimare p e C.\n');
end
fprintf('\n');

% --- Salvataggio dei grafici per il README ---

% 1. Costruisco il percorso della cartella img accanto allo script
cartella = fullfile(fileparts(mfilename('fullpath')), 'img');

% 2. Creo la cartella se non esiste
if ~exist(cartella, 'dir')
    mkdir(cartella);
end

% 3. Salvo le figure 4 e 5 come immagini
nfig = [4 5];
nomi = {'fig4_test_funzione.png', 'fig5_test_convergenza.png'};
for i = 1:length(nfig)
    exportgraphics(figure(nfig(i)), fullfile(cartella, nomi{i}), 'Resolution', 150);
end







