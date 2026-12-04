function [complexes] = picture_reader(path,n)
    %{
    Funkcja przyjmuje jako argumenty ścieżkę do pliku png oraz liczbę
    punktów na które ma podzielić kontur. Zwraca macierz 1 na N liczb zespolonych
    tworzących kontur.
    IMP : returns f(t) without doubling the last element
    %}

    %Wczytanie
    image = imread(path);
    image = rgb2gray(image);
    image = image > 128;
    image = 1 - image;
    [rows,columns] = size(image);

    %Znalezienie konturu
    C_matrix = contourc(image, [0.5 0.5]);
    pixels = C_matrix(:,2:end);
    %Konieczne ze względu na to że contourc obraca nasz obraz
    % contourc może zwrócić kilka konturów; każdy zaczyna się kolumną nagłówka
    % [poziom; liczba punktów]. Wybieramy najdłuższy kontur.
    pixels = [];
    k = 1;
    while k < size(C_matrix, 2)
        K = C_matrix(2, k);
        kontur = C_matrix(:, k+1 : k+K);
        if size(kontur, 2) > size(pixels, 2)
            pixels = kontur;
        end
        k = k + K + 1;
    end
    pixels(2,:) = pixels(2,:) * -1;
    %Liczenie odległości
    dx = diff(pixels(1,:));
    dy = diff(pixels(2,:));
    d = sqrt(dx.^2 + dy.^2);
    length = sum(d);
    cum_d = cumsum(d);

    size(pixels);
    size(dx);

    %Wybór punktów równomiernie rozmieszczonych
    point_distances = [0:length/n:length - length/n];
    indexes = discretize(point_distances, cum_d);
    %To jest po to żeby uwzględnić też pierwszy punkt
    indexes(isnan(indexes)) = 0;
    indexes = indexes + 1;

    %Wybór jakie piksele na rysunku będą odpowiadały kolejnym punktom
    points = pixels(:,indexes);
    complexes = points(1,:) + 1i * points(2,:);

    % Poniżej podaje inny sposób, który pomaga wyliczyć
    % dokładne wsp. punktów w tych odległościach
    % s = [0, cum_d];
    % t = (0:n-1) * length / n;
    % x = interp1(s, pixels(1,:), t);
    % y = interp1(s, pixels(2,:), t);
    % complexes = x + 1i * y;


    %Wykres - nie jest konieczny na razie tylko dla pokazu
    plot(complexes,'.');
    xlim([0 columns]);
    ylim([-rows 0]);
   

end 