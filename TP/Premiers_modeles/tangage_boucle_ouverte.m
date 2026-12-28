clear;
clc;

num = [1.151 0.1774];
den = [1 0.739 0.921 0];

G = tf(num, den);

delta_e = deg2rad(1);
[y, t] = step(delta_e*G, 20);

figure;

plot(t, rad2deg(y), 'LineWidth', 2);

grid on;

xlabel('Temps (s)');
ylabel("Représentation de l'angle (deg)");
title("Réponse de l'avion en boucle ouverte");
