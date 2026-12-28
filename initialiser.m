% Initialise les chemins et les variables, sans charger les anciens TP.
root = fileparts(mfilename('fullpath'));
addpath(root,fullfile(root,'Modeles'),fullfile(root,'Scripts'),fullfile(root,'Scripts','Tests'));
Fe = 50; Ts = 1/Fe;
A = [-0.313 56.7 0; -0.0139 -0.426 0; 0 56.7 0];
B = [0.232; 0.0203; 0]; C = [0 0 1]; D = 0;
Simulink.fileGenControl('set','CacheFolder',fullfile(root,'build','cache'), ...
    'CodeGenFolder',fullfile(root,'build','codegen'),'createDir',true);
