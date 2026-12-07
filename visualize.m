 %% Ładna animacja epicykli Fouriera

% --- Parametry ---
plik   = 'Test_contour_3.png';
M      = 512;
N      = 128;
klatki = M;              % liczba klatek animacji (jeden pełny obieg) domyslnie M
obiegi = 2;              % ile razy obiegamy kontur
ogon   = 0.7;            % jaka część obiegu zostaje widoczna (0.5 = pół konturu, 1 = linia nie znika)
zapisz_gif = false;  % true = zapis do pliku epicykle.gif
count_error = true;

% --- Dane: punkty i współczynniki ---
z = picture_reader(fullfile('contours', plik), M);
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
t = (0:obiegi*klatki-1) / klatki;            % chwile t z [0, obiegi)
ramiona  = cN .* exp(2i * pi * t.' * n);     % klatki x (2N+1): każda strzałka w każdej chwili
koncowki = cumsum(ramiona, 2);               % końce kolejnych strzałek (łańcuch)
slad     = koncowki(:, end);                 % koniec ostatniej strzałki = rysowana krzywa

% --- Okno wykresu ---
ekran = get(groot, 'ScreenSize');            % [1 1 szerokość wysokość]
bok   = min(800, round(0.75 * ekran(4)));    % okno musi zmieścić się na wysokość ekranu
fig = figure('Color', 'k', 'Position', [100 100 bok bok]);
movegui(fig, 'center');                      % okno na środek ekranu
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
for k = 1:obiegi*klatki
    lancuch = [0, koncowki(k, :)];           % od środka przez końce wszystkich strzałek
    srodki  = lancuch(1:end-1);

    okregi = srodki.' + promienie.' .* kolo; % (2N+1) x 80: okrąg wokół początku każdej strzałki
    okregi = [okregi, NaN(numel(srodki), 1)].';
    okregi = okregi(:).';                    % jeden długi wektor, okręgi rozdzielone NaN

    set(h_okregi,  'XData', real(okregi),     'YData', imag(okregi));
    set(h_ramiona, 'XData', real(lancuch),    'YData', imag(lancuch));
    od = max(1, k - round(ogon * klatki));   % najstarszy punkt śladu, który jeszcze widać
    set(h_slad,    'XData', real(slad(od:k)), 'YData', imag(slad(od:k)));
    set(h_punkt,   'XData', real(slad(k)),    'YData', imag(slad(k)));
    drawnow;

    if zapisz_gif
        exportgraphics(fig, 'epicykle.gif', 'Append', k > 1);
    end
end