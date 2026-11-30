% ==== ESEMPIO: condizionamento delle matrici di Hilbert (slide 10-11) ====
clear; clc;

%% Parametri di input
nmin = 3;                            % Ordine minimo
nmax = 15;                           % Ordine massimo
inv_epsm = 1 / eps;                  % 1/precisione di macchina: soglia di "singolarita' numerica"

%% Calcolo il condizionamento di hilb(n) per n = nmin, ..., nmax
nn = (nmin:nmax)';                   % Vettore degli ordini
kappa = zeros(size(nn));             % Numeri di condizionamento (norma 2)
for k = 1:length(nn)
    H = hilb(nn(k));                 % 1. Costruisco la matrice di Hilbert di ordine n
    kappa(k) = cond(H);              % 2. Calcolo il numero di condizionamento
end

fprintf('%5s %16s\n', 'n', 'cond(hilb(n))');
fprintf('%5d %16.4e\n', [nn, kappa]');
fprintf('\n1/eps = %.4e\n', inv_epsm);

%% Grafico del condizionamento in scala semilogaritmica
figure(1); clf;
% 1. Disegno il condizionamento al variare di n
semilogy(nn, kappa, 'bo-', 'LineWidth', 1.5);
hold on;
% 2. Disegno la soglia 1/eps
yline(inv_epsm, 'r--', 'LineWidth', 1.5);
hold off;
% 3. Aggiungo titolo, etichette, legenda e griglia
title('Condizionamento delle matrici di Hilbert');
xlabel('ordine n');
ylabel('cond(hilb(n))  (scala log)');
legend('cond(hilb(n))', '1/eps', 'Location', 'northwest');
grid on;

% --- Salvataggio del grafico per il README ---
cartella = fullfile(fileparts(mfilename('fullpath')), 'img');                     % Cartella img accanto allo script
if ~exist(cartella, 'dir'), mkdir(cartella); end                                   % La creo se non esiste
exportgraphics(figure(1), fullfile(cartella, 'hilb.png'), 'Resolution', 150);      % Salvo il grafico
