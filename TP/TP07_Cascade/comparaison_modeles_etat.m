clear;
close all;
clc;

Fe = 50;
Ts = 1/Fe;

% A : Dynamique de l'avion
A = [-0.313   56.7    0;
    -0.0139 -0.426   0;
    0       56.7    0];

% B : Influence de la gouverne
B = [0.232;
    0.0203;
    0];

% C : Recuperation du tangage uniquement
C = [0 0 1];

% D : Transmission directe
D = 0;

sys = ss(A, B, C, D);
num = [1.151 0.1774];
den = [1 0.739 0.921 0];
G = tf(num, den);
t = 0:0.01:20;

figure;
step(sys, G, t);

legend("Representation d'etat", "Fonction de transfert", 'Location', 'best');

title("Comparaison des deux modeles de l'avion");
grid on;

C = eye(3);
D = zeros(3,1);
figure;
sys_complet = ss(A, B, C, D);
sys_complet.OutputName = {'Incidence', 'q normalise', 'Tangage'};
hold on;
step(sys_complet, t);
title("Systeme complet");
