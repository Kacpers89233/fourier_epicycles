function c = my_dft(z)
    %{  
        my_dft - Discrete Fourier Transform, vectorized code
        z - vector 1xM of complex numbers (contour points)
        Output :
        c - vector 1xM factors c_n, n = 0..M-1;
    %}

    z = z(:);
    M = length(z);
    n = (0:M-1).';
    j = 0:M-1;
    W = exp(-2i * pi * n * j / M);
    c = (W * z).' / M;
    
end