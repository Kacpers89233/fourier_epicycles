%% Uruchom raz po włączeniu MATLAB-a, przed innymi skryptami
folder = fileparts(mfilename('fullpath'));   % główny folder projektu
cd(folder);                                  % ścieżki w skryptach liczą się od tego miejsca
addpath(genpath(fullfile(folder, 'maths'))); % maths i wszystkie jego podfoldery
addpath(fullfile(folder, 'analysis'));
clear folder;
