function c = my_dft_loop(z)
%   my_dft_loop - dyskretna transformata Fouriera liczona w pętlach.
%   c = my_dft_loop(z)
%   z - wektor 1xM liczb zespolonych (punkty konturu)
%   c - wektor 1xM współczynników c_n, n = 0..M-1

M = length(z);
c = zeros(1, M);
for n = 0:M-1
    suma = 0;
    for j = 0:M-1
        suma = suma + z(j+1) * exp(-2i * pi * n * j / M);
    end
    c(n+1) = suma / M;
end
end