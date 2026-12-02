function [] = visualize(c_list,fq)
    %{
        Funckja wizualizuje epicykle Fouriera razem ze strzałkami zataczają
        cymi kręgi. Przyjmuje argumenty : 
        c_list : lista współczynników c obliczona w c_calculation
        fq : czynnik mówiący nam o tym jak dokładne ma być rysowanie.
    %}

    %Tworzymy listę indeksów niezbędną do wyliczenia rotation_matrix
    L = size(c_list,2);
    indexes = 1:L;

    if mod(L,2) == 0
        indexes = indexes - L/2;
    else
        indexes = indexes - ceil(L/2);
    end

    %Liczymy rotation matrix  
    rotation_arguments = 2 * pi * indexes;
    t = (0:fq:5)';
    matrix = t * rotation_arguments;
    rotation_matrix = cos(matrix) + 1i * sin(matrix);

    %Układamy strzałki tak, by rysować od najdłuższej do najkrótszej
    [~, sort_idx] = sort(abs(c_list), 'descend');
    c_list = c_list(sort_idx);
    rotation_matrix = rotation_matrix(:,sort_idx);

    %Liczymy wartości jakie osiągają kolejne strzałki podczas epicykli
    f_values = (rotation_matrix .* c_list);
    f_values = cumsum(f_values,2);
    last_f_values = f_values(:,end ).';

    %Część wykresowa
    figure;
    axis equal;
    grid on;
    hold on;

    axis([-450 450 -450 450]);

    % 2. Tworzymy obiekt animowanej linii, która będzie się "dorysowywać"
    animowana_linia = animatedline('Color', 'r', 'LineWidth', 2);

    %Tworzymy linię ramion
    linia_ramion = plot(0, 0, 'b-o', 'LineWidth', 1.5, 'MarkerFaceColor', 'b');

    set(gcf, 'Renderer', 'opengl');

    % 3. Pętla rysująca
    for k = 1:length(t)

        t_start = tic;

        z_chain = [0, f_values(k, :)]; 

        % Aktualizujemy pozycję ramion na wykresie
        set(linia_ramion, 'XData', real(z_chain), 'YData', imag(z_chain));

        % Dodajemy kolejny punkt do animacji (bierzemy część rzeczywistą i urojoną)
        addpoints(animowana_linia, real(last_f_values(1,k)), imag(last_f_values(1,k)));

        elapsed = toc(t_start);

        if elapsed < 0.002
            pause(0.002 - elapsed);
        end

        % Odświeżamy widok okna graficznego
        drawnow limitrate;
    end

end