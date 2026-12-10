%% Analysis of MSE error and reference error.
%% We keep M fix for 1024 and calculate the errors for different
%% Ns number (numbers of arrows drawing) to show the differences in this aspect
%% As a result 2 log plots for ref. error and MSE are create, and the table, 
%% everyting put in the plots folder.

clear; close all;

plik = 'dual_arrows.png';                 % The file we are going to work on
M  = 1024;                                   % Fix number of points on contour
Ns = 2.^(0:8);                               % N = 1, 2, 4, ..., 256 (N < M/2)

z = picture_reader(fullfile('contours', plik), M);
close(gcf);                                  % picture_reader draws view, we close it.
z = z - mean(z);                             % middle of contour in (0, 0)
c = my_fft(z);

mse   = zeros(size(Ns));
ewzgl = zeros(size(Ns));
for i = 1:numel(Ns);
    [mse(i), ewzgl(i)] = errors(z, reconstruct(c, Ns(i)));
end

figure('Color', 'w', 'Position', [100 100 1100 450]);
uklad = tiledlayout(1, 2, 'TileSpacing', 'compact');
title(uklad, sprintf('Reconstruction error vs. N (%s, M = %d)', plik, M), ...
    'Interpreter', 'none');                

nexttile;
loglog(Ns, mse, 'o-', 'LineWidth', 1.5, 'Color', [0 0.45 0.74], 'MarkerFaceColor', [0 0.45 0.74]);
grid on;  xticks(Ns);  xlim([Ns(1) Ns(end)]);
xlabel('Number of harmonics N');  ylabel('MSE [pixels^2]');
title('MSE');

nexttile;
loglog(Ns, 100 * ewzgl, 'o-', 'LineWidth', 1.5, 'Color', [0.85 0.33 0.1], 'MarkerFaceColor', [0.85 0.33 0.1]);
grid on;  xticks(Ns);  xlim([Ns(1) Ns(end)]);
ylim([0.1 100]);
xlabel('Number of harmonics N');  ylabel('Relative error [%]');
title('Relative error');

tabela = table(Ns.', mse.', 100 * ewzgl.', 'VariableNames', {'N', 'MSE', 'Relative error [%]'});
disp(tabela);

[~, rysunek] = fileparts(plik);
nazwa = sprintf('errors_%s_M%d', rysunek, M);
exportgraphics(uklad, fullfile('output_data', 'plots', [nazwa '.png']), 'Resolution', 300);
writetable(tabela, fullfile('output_data', 'tables', [nazwa '.xlsx']), 'WriteMode', 'replacefile');

% --- Tabelka jako obrazek ---
wys  = 40 + 26 * height(tabela);             % wysokość dopasowana do liczby wierszy
okno = uifigure('Color', 'w', 'Position', [100 100 500 wys+50]);
uilabel(okno, 'Text', sprintf('Reconstruction error (%s, M = %d)', plik, M), ...
    'Position', [10 wys+15 480 25], 'HorizontalAlignment', 'center', ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontColor', 'k');
tab = uitable(okno, 'Data', tabela, 'Position', [10 10 480 wys]);
addStyle(tab, uistyle('HorizontalAlignment', 'center'));
drawnow;
exportapp(okno, fullfile('output_data', 'tables', [nazwa '.png']));
close(okno);
