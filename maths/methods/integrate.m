function c = integrate(z, metoda)
    %   integrate - współczynniki Fouriera liczone wybraną metodą całkowania.
    %   z      - wektor 1xM punktów konturu (dla Simpsona M parzyste)
    %   metoda - @rect_method albo @simp_method
    %   c      - wektor 1xM współczynników c_n, n = 0..M-1
    M = length(z);
    c = zeros(1, M);
    for n = 0:M-1
        c(n+1) = metoda(z, 1/M, n);
    end
end