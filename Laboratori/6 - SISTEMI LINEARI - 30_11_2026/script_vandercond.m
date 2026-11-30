% ==== ESEMPIO: condizionamento delle matrici di Vandermonde (slide 15-16) ====
clear; clc;

%% Parametri di input
nmin = 3;                            % Ordine minimo
nmax = 10;                           % Ordine massimo
a = 1;                               % Estremo sinistro dei punti
b = 2;                               % Estremo destro dei punti

%% Calcolo il condizionamento di vander(x) per n = nmin, ..., nmax
nn = (nmin:nmax)';                   % Vettore degli ordini
vcond = zeros(size(nn));             % Numeri di condizionamento (norma 2)
for k = 1:length(nn)
    n = nn(k);
    x = a : (b - a)/(n - 1) : b;     % 1. n punti equispaziati in [a, b] (slide 15)
    V = vander(x);                   % 2. Matrice di Vandermonde di ordine n
    vcond(k) = cond(V);              % 3. Calcolo il numero di condizionamento
end

fprintf('%5s %16s\n', 'n', 'cond(vander(x))');
fprintf('%5d %16.4e\n', [nn, vcond]');

% Esempio: la matrice per n = 3 (per vedere com'e' fatta)
x3 = a : (b - a)/2 : b;
fprintf('\nvander(x) per n = 3, x = [%g %g %g]:\n', x3);
fprintf('%8.4f %8.4f %8.4f\n', vander(x3)');

%% Grafico del condizionamento in scala semilogaritmica (slide 16)
figure(1); clf;
% 1. Disegno il condizionamento al variare di n
semilogy(nn, vcond, 'ro-', 'LineWidth', 1.5);
% 2. Aggiungo titolo, etichette e griglia
title('Condizionamento della matrice di Vandermonde');
xlabel('dimensione della matrice n');
ylabel('cond(vander(x))  (scala log)');
grid on;

% --- Salvataggio del grafico per il README ---
cartella = fullfile(fileparts(mfilename('fullpath')), 'img');                        % Cartella img accanto allo script
if ~exist(cartella, 'dir'), mkdir(cartella); end                                      % La creo se non esiste
exportgraphics(figure(1), fullfile(cartella, 'vandercond.png'), 'Resolution', 150);   % Salvo il grafico



