function slad = rekonstrukcja(c, N)
    %   rekonstrukcja - odtwarza punkty konturu z 2N+1 strzałek.
    %   c    - wektor 1xM współczynników Fouriera (n = 0..M-1, bez fftshift)
    %   N    - liczba strzałek z każdej strony (n = -N..N), N < M/2
    %   slad - wektor 1xM odtworzonych punktów
    M = numel(c);
    idx = mod(-N:N, M) + 1;       % pozycje strzałek n = -N..N w tablicy c
    cN = zeros(1, M);
    cN(idx) = c(idx);             % zostaw tylko te strzałki
    slad = M * ifft(cN);
end
