function [mse, emax, ewzgl] = bledy_rekonstrukcji(z, c, N)
%BLEDY_REKONSTRUKCJI MSE, E_max i błąd względny konturu z 2N+1 strzałek.
%   z - wektor 1xM punktów konturu
%   c - wektor 1xM współczynników Fouriera (kolejność z fft: n = 0..M-1)
%   N - liczba strzałek z każdej strony (n = -N..N), N < M/2
M = numel(z);
idx = mod(-N:N, M) + 1;           % pozycje strzałek n = -N..N w tablicy c
cN = zeros(1, M);  cN(idx) = c(idx);   % zostaw tylko te strzałki
r = z - M * ifft(cN);             % różnica: oryginał minus odtworzony kształt
mse = mean(abs(r).^2);  
emax = max(abs(r));
ewzgl = norm(r) / norm(z);
end