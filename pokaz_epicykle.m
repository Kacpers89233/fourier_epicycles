%% Ładna animacja epicykli Fouriera

% --- Parametry ---
plik       = 'Test_kontur.png';  % obrazek
M          = 512;                % liczba punktów konturu (potęga 2)
N          = 40;                 % strzałki z każdej strony (razem 2N+1)
klatki     = 600;                % liczba klatek animacji (jeden pełny obieg)
zapisz_gif = false;              % true = zapis do pliku epicykle.gif

% --- Dane: punkty i współczynniki ---
z = picture_reader(plik, M);
close(gcf);                      % picture_reader rysuje podgląd, zamykamy go
z = z - mean(z);                 % środek kształtu w (0, 0)

c = fftshift(my_fft(z));         % c_{-M/2} ... c_0 ... c_{M/2-1}
srodek = M/2 + 1;
n  = -N:N;                       % numery strzałek
cN = c(srodek-N : srodek+N);     % ich współczynniki

[~, kolejnosc] = sort(abs(cN), 'descend');   % strzałki od najdłuższej
n  = n(kolejnosc);
cN = cN(kolejnosc);

% --- Pozycje strzałek we wszystkich klatkach naraz ---
t = (0:klatki-1) / klatki;                   % chwile t z [0, 1)
ramiona  = cN .* exp(2i * pi * t.' * n);     % klatki x (2N+1): każda strzałka w każdej chwili
koncowki = cumsum(ramiona, 2);               % końce kolejnych strzałek (łańcuch)
slad     = koncowki(:, end);                 % koniec ostatniej strzałki = rysowana krzywa

% --- Okno wykresu ---
fig = figure('Color', 'k', 'Position', [100 100 800 800]);
ax  = axes(fig, 'Color', 'k', 'XColor', 'none', 'YColor', 'none');
hold(ax, 'on'); axis(ax, 'equal');
zakres = 1.15 * max(abs(koncowki(:)));
axis(ax, [-1 1 -1 1] * zakres);
title(ax, sprintf('Epicykle Fouriera: %d strzałek', 2*N+1), ...
    'Color', 'w', 'FontSize', 14);

plot(ax, real([z z(1)]), imag([z z(1)]), ...          % oryginał w tle
    'Color', [1 1 1 0.15], 'LineWidth', 1);
h_okregi  = plot(ax, NaN, NaN, 'Color', [0.45 0.45 0.6], 'LineWidth', 0.5);
h_ramiona = plot(ax, NaN, NaN, 'Color', [0.9 0.9 1], 'LineWidth', 1);
h_slad    = plot(ax, NaN, NaN, 'Color', [1 0.8 0.2], 'LineWidth', 2.5);
h_punkt   = plot(ax, NaN, NaN, 'o', 'MarkerSize', 6, ...
    'MarkerFaceColor', [1 0.4 0.2], 'MarkerEdgeColor', 'none');

kolo = exp(1i * linspace(0, 2*pi, 80));      % wzór okręgu jednostkowego
promienie = abs(cN);

% --- Animacja ---
for k = 1:klatki
    lancuch = [0, koncowki(k, :)];           % od środka przez końce wszystkich strzałek
    srodki  = lancuch(1:end-1);

    okregi = srodki.' + promienie.' .* kolo; % (2N+1) x 80: okrąg wokół początku każdej strzałki
    okregi = [okregi, NaN(numel(srodki), 1)].';
    okregi = okregi(:).';                    % jeden długi wektor, okręgi rozdzielone NaN

    set(h_okregi,  'XData', real(okregi),     'YData', imag(okregi));
    set(h_ramiona, 'XData', real(lancuch),    'YData', imag(lancuch));
    set(h_slad,    'XData', real(slad(1:k)),  'YData', imag(slad(1:k)));
    set(h_punkt,   'XData', real(slad(k)),    'YData', imag(slad(k)));
    drawnow;

    if zapisz_gif
        exportgraphics(fig, 'epicykle.gif', 'Append', k > 1);
    end
end