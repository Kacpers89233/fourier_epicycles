%% This script runs the dft_loop using two different methods of calculating
%% an integrate (cn) : Rectangular method and Simpson method. Than it presents 
%% comparison of both methods regarding the error that occurs. The plots 
%% and table are created and put to the output_data
clear; close all;

plik = 'dual_arrows.png';
M  = 1024;                                   % const number of points on the contour (even)
Ns = [2.^(0:8), 384, 511];                   % N = 1, 2, 4, ..., 256, 384, 511 (must be N < M/2)

z = picture_reader(fullfile('contours', plik), M);
close(gcf);                                  % picture_reader draws a view, we close it
z = z - mean(z);                             % middle of the shape in (0, 0)

c_rect = integrate(z, @rect_method);
c_simp = integrate(z, @simp_method);

e_rect = zeros(size(Ns));
e_simp = zeros(size(Ns));
for i = 1:numel(Ns)
    [~, e] = errors(z, reconstruct(c_rect, Ns(i)));  e_rect(i) = 100 * e;
    [~, e] = errors(z, reconstruct(c_simp, Ns(i)));  e_simp(i) = 100 * e;
end


figure('Color', 'w', 'Position', [100 100 800 500]);
loglog(Ns, e_rect, 'o-', 'LineWidth', 2.5, 'Color', [0 0.45 0.74], 'MarkerFaceColor', [0 0.45 0.74]);
hold on;
loglog(Ns, e_simp, 's--', 'LineWidth', 1.5, 'Color', [0.85 0.33 0.1], 'MarkerFaceColor', [0.85 0.33 0.1]);
grid on;  xticks(2.^(0:9));  xlim([1 512]);
ylim([10^floor(log10(min([e_rect e_simp]))), 100]);
legend({'Rectangle rule', 'Simpson''s rule'}, 'Location', 'southwest');
xlabel('Number of harmonics N');  ylabel('Relative error [%]');
title(sprintf('Rectangle rule vs. Simpson''s rule (%s, M = %d)', plik, M), 'Interpreter', 'none');

tabela = table(Ns.', e_rect.', e_simp.', ...
    'VariableNames', {'N', 'Rectangle [%]', 'Simpson [%]'});
disp(tabela);

[~, rysunek] = fileparts(plik);
nazwa = sprintf('methods_%s_M%d', rysunek, M);
exportgraphics(gcf, fullfile('output_data', 'plots', [nazwa '.png']), 'Resolution', 300);
writetable(tabela, fullfile('output_data', 'tables', [nazwa '.xlsx']), 'WriteMode', 'replacefile');

wys  = 40 + 26 * height(tabela);
okno = uifigure('Color', 'w', 'Position', [100 100 500 wys+50]);
uilabel(okno, 'Text', sprintf('Relative error of both methods (%s, M = %d)', plik, M), ...
    'Position', [10 wys+15 480 25], 'HorizontalAlignment', 'center', ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontColor', 'k');
tab = uitable(okno, 'Data', tabela, 'Position', [10 10 480 wys]);
addStyle(tab, uistyle('HorizontalAlignment', 'center'));
drawnow;
exportapp(okno, fullfile('output_data', 'tables', [nazwa '.png']));
close(okno);


Nz = 300:M/2-1;
ez_rect = zeros(size(Nz));
ez_simp = zeros(size(Nz));
for i = 1:numel(Nz)
    [~, e] = errors(z, reconstruct(c_rect, Nz(i)));  ez_rect(i) = 100 * e;
    [~, e] = errors(z, reconstruct(c_simp, Nz(i)));  ez_simp(i) = 100 * e;
end


figure('Color', 'w', 'Position', [150 150 800 500]);
semilogy(Nz, ez_rect, '-', 'LineWidth', 2.5, 'Color', [0 0.45 0.74]);
hold on;
semilogy(Nz, ez_simp, '--', 'LineWidth', 2, 'Color', [0.85 0.33 0.1]);
grid on;  xticks([300:20:500, 511]);  xlim([300 512]);
ylim([10^floor(log10(min([ez_rect ez_simp]))), 100]);
legend({'Rectangle rule', 'Simpson''s rule'}, 'Location', 'northwest');
xlabel('Number of harmonics N');  ylabel('Relative error [%]');
title(sprintf('Zoom on N from 300 to 511 (%s, M = %d)', plik, M), 'Interpreter', 'none');


wybrane = ismember(Nz, [300 350 400 450 480 490 500 505 508 510 511]);
tabela_z = table(Nz(wybrane).', ez_rect(wybrane).', ez_simp(wybrane).', ...
    'VariableNames', {'N', 'Rectangle [%]', 'Simpson [%]'});
disp(tabela_z);


nazwa_z = [nazwa '_zoom'];
exportgraphics(gcf, fullfile('output_data', 'plots', [nazwa_z '.png']), 'Resolution', 300);
writetable(tabela_z, fullfile('output_data', 'tables', [nazwa_z '.xlsx']), 'WriteMode', 'replacefile');
writetable(tabela_z, fullfile('output_data', 'tables', [nazwa_z '.csv']));


wys  = 40 + 26 * height(tabela_z);
okno = uifigure('Color', 'w', 'Position', [100 100 500 wys+50]);
uilabel(okno, 'Text', sprintf('Relative error for N from 300 to 511 (%s, M = %d)', plik, M), ...
    'Position', [10 wys+15 480 25], 'HorizontalAlignment', 'center', ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontColor', 'k');
tab = uitable(okno, 'Data', tabela_z, 'Position', [10 10 480 wys]);
addStyle(tab, uistyle('HorizontalAlignment', 'center'));
drawnow;
exportapp(okno, fullfile('output_data', 'tables', [nazwa_z '.png']));
close(okno);
