function [complexes] = picture_reader(path,n)
    %{
        Function changes the raw black contour into the vector of n
        equally distributed points lying on the contour
        path - path to the .png file with contour
        n - number of complex numbers we want to describe the contour
        Output : 
        complexes - 1 x M vector of complex numbers describing the contour
    %}

    %Loading an image 
    image = imread(path);
    image = rgb2gray(image);
    image = image > 128;
    image = 1 - image;
    [rows,columns] = size(image);

    %Finding a contour
    C_matrix = contourc(image, [0.5 0.5]);
    pixels = C_matrix(:,2:end);

    %The function contourc returns the matrix 2 by M where M is the 
    %number of points on the contour. If there is more than one contours 
    %it returns all of them this code is to ignore that.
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
    %Because contourc inverses the y axis
    pixels(2,:) = pixels(2,:) * -1;

    %Counting the distances on the contour
    dx = diff(pixels(1,:));
    dy = diff(pixels(2,:));
    d = sqrt(dx.^2 + dy.^2);
    length = sum(d);
    cum_d = cumsum(d);

    size(pixels);
    size(dx);

    %We choose n equally distributed points
    point_distances = [0:length/n:length - length/n];
    indexes = discretize(point_distances, cum_d);

    %We want to include 1st point
    indexes(isnan(indexes)) = 0;
    indexes = indexes + 1;

    %We choose which pixels are goint to be set to be points of the contour
    points = pixels(:,indexes);
    complexes = points(1,:) + 1i * points(2,:);

    %The plot - it is not highly necessary here.
    plot(complexes,'.');
    xlim([0 columns]);
    ylim([-rows 0]);
   

end 