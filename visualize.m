%Animation of fourier cycles for a particle image, number of points on
%contour and number of arrows
plik   = 'dual_arrows.png';

M      = 512; % Number of points the contour is divided into
N      = 128; % Number of arrows
klatki = M;   %Number of points of points on the contour we are going to draw
obiegi = 2;   % How many times are we going to drive the contour 
ogon   = 0.9;           
count_error = true;


z = picture_reader(fullfile('contours', plik), M);
close(gcf);                      
z = z - mean(z);                

c = fftshift(my_fft(z));  
srodek = M/2 + 1;
n  = -N:N;                       
cN = c(srodek-N : srodek+N);    

[~, kolejnosc] = sort(abs(cN), 'descend');  
n  = n(kolejnosc);
cN = cN(kolejnosc);

t = (0:obiegi*klatki-1) / klatki;           
ramiona  = cN .* exp(2i * pi * t.' * n);    
koncowki = cumsum(ramiona, 2);               
slad     = koncowki(:, end);           

%Plot
ekran = get(groot, 'ScreenSize');      
bok   = min(800, round(0.75 * ekran(4)));  
fig = figure('Color', 'k', 'Position', [100 100 bok bok]);
movegui(fig, 'center');                      
ax  = axes(fig, 'Color', 'k', 'XColor', 'none', 'YColor', 'none');
hold(ax, 'on'); axis(ax, 'equal');
zakres = 1.15 * max(abs(koncowki(:)));
axis(ax, [-1 1 -1 1] * zakres);
title(ax, sprintf('Epicykle Fouriera: %d strzałek', 2*N+1), ...
    'Color', 'w', 'FontSize', 14);

plot(ax, real([z z(1)]), imag([z z(1)]), ...        
    'Color', [1 1 1 0.15], 'LineWidth', 1);
h_okregi  = plot(ax, NaN, NaN, 'Color', [0.45 0.45 0.6], 'LineWidth', 0.5);
h_ramiona = plot(ax, NaN, NaN, 'Color', [0.9 0.9 1], 'LineWidth', 1);
h_slad    = plot(ax, NaN, NaN, 'Color', [1 0.8 0.2], 'LineWidth', 2.5);
h_punkt   = plot(ax, NaN, NaN, 'o', 'MarkerSize', 6, ...
    'MarkerFaceColor', [1 0.4 0.2], 'MarkerEdgeColor', 'none');

kolo = exp(1i * linspace(0, 2*pi, 80));   
promienie = abs(cN);

% --- Animacja ---
for k = 1:obiegi*klatki
    lancuch = [0, koncowki(k, :)];        
    srodki  = lancuch(1:end-1);

    okregi = srodki.' + promienie.' .* kolo; 
    okregi = [okregi, NaN(numel(srodki), 1)].';
    okregi = okregi(:).';                 

    set(h_okregi,  'XData', real(okregi),     'YData', imag(okregi));
    set(h_ramiona, 'XData', real(lancuch),    'YData', imag(lancuch));
    od = max(1, k - round(ogon * klatki)); 
    set(h_slad,    'XData', real(slad(od:k)), 'YData', imag(slad(od:k)));
    set(h_punkt,   'XData', real(slad(k)),    'YData', imag(slad(k)));
    drawnow;

end