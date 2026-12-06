function c = my_dft(z)
%   my_dft - Dyskretna transformata Fouriera w postaci macierzowej.
%   c = my_dft(z)
%   z - wektor 1xM liczb zespolonych (punkty konturu)
%   c - wektor 1xM współczynników c_n, n = 0..M-1
    z = z(:);
    M = length(z);
    n = (0:M-1).';
    j = 0:M-1;
    W = exp(-2i * pi * n * j / M);
    c = (W * z).' / M;
end