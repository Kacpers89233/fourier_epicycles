function [blad, bladwzgld] = errors(input, output)
    %   errors - błędy między wczytanym konturem a odtworzonym.
    %   input     - punkty wczytanego konturu
    %   output    - punkty odtworzone w tych samych chwilach t
    %   blad      - MSE
    %   bladwzgld - błąd względny (0.01 = 1%)

    d = input(:) - output(:);     % (:) robi z obu kolumny, więc nie trzeba transponować
    blad = mean(abs(d).^2);
    bladwzgld = norm(d) / norm(input(:));
end
