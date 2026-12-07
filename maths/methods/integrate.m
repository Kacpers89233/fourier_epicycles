function c = integrate(z, metoda)
    %{
        We return the vector of cn values, using different methods to 
        calculate it
        z  - vector 1xM points on the contour
        method - @rect_method or @simp_method
        Output :
        c  - vector 1xM factor c_n, n = 0..M-1
    %}

    M = length(z);
    c = zeros(1, M);
    for n = 0:M-1
        %counting each of the cn factors
        c(n+1) = metoda(z, 1/M, n);
    end
end