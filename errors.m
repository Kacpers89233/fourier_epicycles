function [blad,bladwzgld] = MSE(input,output)
    %{Funkcja liczy błąd między naszym konturem a tym wczytanym.
    
     %}
    
    d = (abs(output - input)).^2;
    blad = mean(d)
    
    bladwzgl = norm(z - slad.') / norm(z);
end