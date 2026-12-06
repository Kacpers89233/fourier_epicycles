function c = my_fft(z)
%   FFT - Szybka transformata Fouriera.
%   c = my_fft(z)
%   z - wektor M liczb zespolonych (punkty konturu), M = potęga 2
%   c - wektor 1xM współczynników c_n dla n = 0..M-1
    z = z(:).';
    M = length(z);
    if M < 1 || bitand(M, M-1) ~= 0
        error('my_fft: liczba punktów musi być potęgą 2.');
    end
    c = fft_rek(z) / M;
end

function X = fft_rek(z)
    M = length(z);
    if M == 1
        X = z;
        return;
    end

    E = fft_rek(z(1:2:end));
    O = fft_rek(z(2:2:end));

    x = exp(-2i * pi * (0:M/2-1) / M);

    X = [E + x .* O, E - x .* O];
end