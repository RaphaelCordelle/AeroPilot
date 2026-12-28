V = 70;
theta = 5;
alpha = 2;
h0 = 1000;
t = 0:0.1:60;

%%Q1
Angle = deg2rad(theta - alpha) ;
Vitessey = V * sin(Angle);
h = h0 + Vitessey * t;
figure;
grid on;
xlabel('Temps (s)');
ylabel('altitude (m)')
title("Altitude de l'avion en fonction du temps");
idx = find(h >= 1100, 1);
Temps_atteint = t(idx);
disp(Temps_atteint);
