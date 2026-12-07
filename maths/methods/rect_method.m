function [val] = rect_method(f_t, dt,n)
    %{
        This function approximates an integral using an easy
        rectangular method for the fourier_epicycles problem
        in order to estimate certain cn.
        Input arguments :  
        f_t : vector of function values (point for angle 0 appears only
        once)
        dt : small step we make in calculating a sum
        n : index of cn that we want to count (scalar)
    %}

   t = 0:dt:1-dt;
   angles =  -n * 2 * pi * t;
   rotate_multipliers = cos(angles) + 1i * sin(angles);
   integration_arg = f_t .* rotate_multipliers * dt;
   val = sum(integration_arg);
end