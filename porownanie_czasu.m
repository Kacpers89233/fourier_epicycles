%% Punkt 4: czas DFT i FFT w zależności od M
clear; close all;

Ms = 2.^(4:12);                              % M = 16, 32, ..., 4096
metody = {'DFT pętle',   @my_dft_loop, 1024; % nazwa, funkcja, maksymalne M
    'DFT macierz', @my_dft,      4096;
    'FFT własne',  @my_fft,      4096;
    'fft MATLAB',  @fft,         4096};
t = nan(numel(Ms), size(metody, 1));         % czasy: wiersz = M, kolumna = metoda

for i = 1:numel(Ms)
    z = randn(1, Ms(i)) + 1i * randn(1, Ms(i));     % losowe punkty (czas nie zależy od kształtu)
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
title('Czas działania DFT i FFT w zależności od M');

disp(array2table([Ms.' t], 'VariableNames', ['M', metody(:, 1).']));