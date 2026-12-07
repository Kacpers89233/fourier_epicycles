%% This script runs the dft, dft_loop and fft on the data from reading 
%% one of the contours to show the complexity of all the methods. Different
%% M are tested where M is the number of points we divide the contour for.
clear; close all;

plik = 'Test_contour_3.png';                 % kontur, na którym mierzymy czas
Ms = 2.^(4:12);                              % M = 16, 32, ..., 4096
metody = {'DFT pętle',   @my_dft_loop, 1024; % nazwa, funkcja, maksymalne M
    'DFT macierz', @my_dft,      4096;
    'FFT własne',  @my_fft,      4096;
    'fft MATLAB',  @fft,         4096};
t = nan(numel(Ms), size(metody, 1));         % czasy: wiersz = M, kolumna = metoda

for i = 1:numel(Ms)
    z = picture_reader(fullfile('contours', plik), Ms(i));   % ten sam kontur, M punktów
    close(gcf);                              % picture_reader rysuje podgląd, zamykamy go
    z = z - mean(z);                         % środek kształtu w (0, 0)
    for m = 1:size(metody, 1)
        if Ms(i) <= metody{m, 3}
            t(i, m) = timeit(@() metody{m, 2}(z));
        end
    end
end


figure;
plot(Ms, t, 'o-', 'LineWidth', 1.2);  grid on;
legend(metody(:, 1), 'Location', 'northwest');
xlabel('Liczba punktów M');  ylabel('Czas [s]');
title(sprintf('Czas działania DFT i FFT w zależności od M (%s)', plik), ...
    'Interpreter', 'none');                  % bez tego "_" w nazwie pliku robi indeks dolny

tabela = array2table([Ms.' t], 'VariableNames', ['M', metody(:, 1).']);
disp(tabela);

% --- Zapis do folderu output_data ---
[~, rysunek] = fileparts(plik);              % nazwa rysunku bez ".png"
nazwa = sprintf('czas_dft_fft_%s', rysunek); % np. czas_dft_fft_Test_contour_3
exportgraphics(gcf, fullfile('output_data', 'plots', [nazwa '.png']), 'Resolution', 300);
writetable(tabela, fullfile('output_data', 'tables', [nazwa '.xlsx']), 'WriteMode', 'replacefile');

% --- Tabelka jako obrazek ---
wys  = 40 + 26 * height(tabela);             % wysokość dopasowana do liczby wierszy
okno = uifigure('Color', 'w', 'Position', [100 100 700 wys+50]);
uilabel(okno, 'Text', sprintf('Czas działania DFT i FFT w zależności od M [s] (%s)', plik), ...
    'Position', [10 wys+15 680 25], 'HorizontalAlignment', 'center', ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontColor', 'k');
tab = uitable(okno, 'Data', tabela, 'Position', [10 10 680 wys]);
addStyle(tab, uistyle('HorizontalAlignment', 'center'));   % wyśrodkowanie komórek
drawnow;
exportapp(okno, fullfile('output_data', 'tables', [nazwa '.png']));
close(okno);                                 % "close all" nie zamyka okien uifigure