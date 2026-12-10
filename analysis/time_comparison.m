%% This script runs the dft, dft_loop and fft on the data from reading 
%% one of the contours to show the complexity of all the methods. Different
%% M are tested where M is the number of points we divide the contour for.
clear; close all;

plik = 'dual_arrows.png';                 % Our contour
Ms = 2.^(4:12);                              % M = 16, 32, ..., 4096
metody = {'DFT loops',   @my_dft_loop, 1024;
    'DFT matrix', @my_dft,      4096;
    'Own FFT',     @my_fft,      4096;
    'MATLAB fft',  @fft,         4096};
t = nan(numel(Ms), size(metody, 1));

for i = 1:numel(Ms)
    z = picture_reader(fullfile('contours', plik), Ms(i));
    z = z - mean(z);
    for m = 1:size(metody, 1)
        if Ms(i) <= metody{m, 3}
            t(i, m) = timeit(@() metody{m, 2}(z));
        end
    end
end


figure;
plot(Ms, t, 'o-', 'LineWidth', 1.2);  grid on;
legend(metody(:, 1), 'Location', 'northwest');
xlabel('Number of points M');  ylabel('Time [s]');
title(sprintf('DFT and FFT running time vs. M (%s)', plik), ...
    'Interpreter', 'none');

tabela = array2table([Ms.' t], 'VariableNames', ['M', metody(:, 1).']);
disp(tabela);


[~, rysunek] = fileparts(plik);
nazwa = sprintf('time_dft_fft_%s', rysunek);
exportgraphics(gcf, fullfile('output_data', 'plots', [nazwa '.png']), 'Resolution', 300);
writetable(tabela, fullfile('output_data', 'tables', [nazwa '.xlsx']), 'WriteMode', 'replacefile');


wys  = 40 + 26 * height(tabela);
okno = uifigure('Color', 'w', 'Position', [100 100 700 wys+50]);
uilabel(okno, 'Text', sprintf('DFT and FFT running time vs. M [s] (%s)', plik), ...
    'Position', [10 wys+15 680 25], 'HorizontalAlignment', 'center', ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontColor', 'k');
tab = uitable(okno, 'Data', tabela, 'Position', [10 10 680 wys]);
addStyle(tab, uistyle('HorizontalAlignment', 'center'));
drawnow;
exportapp(okno, fullfile('output_data', 'tables', [nazwa '.png']));
close(okno);