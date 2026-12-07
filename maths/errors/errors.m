function [blad, bladwzgld] = errors(png_points, our_points)
    %{
        We calculate the MSE error and reference error of our epicycles
        our_points. 
        png_points : 1:M vector of complex numbers that we read from the
        test contour
        our_points : The points we calculate using some amount of arrows
        (for n_arrows = M error should be very close to zero or zero)
    %}

    d = png_points(:) - our_points(:);     
    blad = mean(abs(d).^2);
    bladwzgld = norm(d) / norm(png_points(:));
end
