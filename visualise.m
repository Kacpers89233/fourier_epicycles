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
    figure('Color', 'k');
    axis equal;
    set(gca, 'Color', 'k', 'XColor', [0.5 0.5 0.5], 'YColor', [0.5 0.5 0.5]);
    hold on;
    axis([-600 600 -600 600]);
    xticks(-500:100:500);

    % 2. Tworzymy obiekt animowanej linii, która będzie się "dorysowywać"
    animowana_linia = animatedline('Color', [1 0.84 0], 'LineWidth', 2);

    % Tworzymy strzałki (0 po czterech wektorach = brak automatycznego skalowania)
    strzalki = quiver(0, 0, 0, 0, 0, 'Color', 'w', 'LineWidth', 0.5, ...
        'MaxHeadSize', 0.3);
    set(gcf, 'Renderer', 'opengl');
    
    %Okrąg jednostkowy
    kolo = [exp(1i * linspace(0, 2*pi, 60)), NaN];
    okregi = plot(0, 0, 'Color', [0.4 0.4 0.4], 'LineWidth', 0.5);

    % 3. Pętla rysująca
    for k = 1:length(t)

        t_start = tic;

        z_chain = [0, f_values(k, :)];

        % Początki strzałek i same ramiona (wektory przesunięć)
        poczatki = z_chain(1:end-1);
        ramiona = diff(z_chain);

        punkty_okregow = poczatki.' + abs(ramiona).' .* kolo;
        punkty_okregow = reshape(punkty_okregow.', 1, []);
        set(okregi, 'XData', real(punkty_okregow), 'YData', imag(punkty_okregow));

        % Aktualizujemy strzałki
        set(strzalki, 'XData', real(poczatki), 'YData', imag(poczatki), ...
            'UData', real(ramiona), 'VData', imag(ramiona));

        % Dodajemy kolejny punkt do animacji (bierzemy część rzeczywistą i urojoną)
        addpoints(animowana_linia, real(last_f_values(1,k)), imag(last_f_values(1,k)));

        elapsed = toc(t_start);
        if elapsed < 0.001
            pause(0.002 - elapsed);
        end

        % Odświeżamy widok okna graficznego
        drawnow limitrate;
    end
end