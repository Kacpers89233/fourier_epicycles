function [] = visualize(c_list,fq)

    L = size(c_list,2)
    indexes = 1:L;
    
    if mod(L,2) == 0
        indexes = indexes - L/2;
    else
        indexes = indexes - ceil(L/2);
    end

    rotation_arguments = 2 * pi * indexes;

    t = (0:fq:1)';

    matrix = t * rotation_arguments;
    rotation_matrix = cos(matrix) + 1i * sin(matrix)

    f_values = (rotation_matrix * (c_list)')'

    figure;
    axis equal;
    grid on;
    hold on;

    % 2. Tworzymy obiekt animowanej linii, która będzie się "dorysowywać"
    animowana_linia = animatedline('Color', 'r', 'LineWidth', 2);

    % 3. Pętla rysująca
    for k = 1:length(t)
        % Dodajemy kolejny punkt do animacji (bierzemy część rzeczywistą i urojoną)
        addpoints(animowana_linia, real(f_values(1,k)), imag(f_values(1,k)));

        % Odświeżamy widok okna graficznego
        drawnow;
    end

end