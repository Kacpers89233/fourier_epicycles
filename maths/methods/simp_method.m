function [val] = simp_method(f_t,dt,n)
    %{
        This function approximates an integral using a Simpson
        method for the fourier_epicycles problem
        in order to estimate certain cn.
        Input arguments :  
        f_t : vector of function values (point for angle 0 appears only
        once)
        dt : small step we make in calculating a sum
        n : index of cn (scalar)
    %}

    f_t = [f_t, f_t(1)];  

    if mod(length(f_t), 2) == 0 || length(f_t) < 3
        error(['Length of f_t + one point f_t(1) must be odd number']);
    end

    %Setting the weights for the sequence of f values
    multiplyer_vector = ones(1,length(f_t));
    multiplyer_vector(2:2:end) = 4;
    multiplyer_vector(3:2:end) = 2;
    multiplyer_vector(1) = 1;
    multiplyer_vector(end) = 1;

    f_t = f_t .* multiplyer_vector;

    t = 0:dt:1;

    %Same as in rect_method
    angles =  -n * 2 * pi * t;
    rotate_multipliers = cos(angles) + 1i * sin(angles);
    integration_arg = f_t .* rotate_multipliers * dt/3;
    val = sum(integration_arg);
    
end