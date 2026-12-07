function c = my_dft_loop(z)
 %{
    my_dft_loop - Discrete Fourier Transform, vectorized code
    z - vector 1xM of complex numbers (contour points)
    Output :
    c - vector 1xM factors c_n, n = 0..M-1;
 %}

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