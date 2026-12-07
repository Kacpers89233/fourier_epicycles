function path = reconstruct(c, N)
    %{
        reconstruct - reconstruct M points of the contour
        the function is used to compare errors Simpson vs rect method.
        c - vector 1xM of cn factors (n = 0..M-1, without fftshift)
        2N is number of arrows we use to draw (n = -N..N), N < M/2
        Output:
        path - vector 1xM of reconstructed points
    %}

    %fftshift makes the vector c indexed in a way -n : n not 0 : 2n
    M = numel(c);
    c = fftshift(c);                  
    srodek = M/2 + 1;
    n  = -N:N;                         
    cN = c(srodek-N : srodek+N);         

    t = (0:M-1) / M;                  
    ramiona = cN .* exp(2i * pi * t.' * n);   
    path = sum(ramiona, 2).';             
end
