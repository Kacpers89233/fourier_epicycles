%% Sets all the file paths in the whole project, so it can work properly
folder = fileparts(mfilename('fullpath'));  
cd(folder);                                  
addpath(genpath(fullfile(folder, 'maths'))); 
addpath(fullfile(folder, 'analysis'));
clear folder;
