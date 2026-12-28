clear;
clc;
close all;

V = 70;
gamma_deg = 10;
gamma10 = deg2rad(gamma_deg);


gamma_deg = 5;
gamma5 = deg2rad(gamma_deg);

gamma_deg = 2;
gamma2 = deg2rad(gamma_deg);

t = 0:0.1:30;

h0 = 1000;

h10 = h0 + V*sin(gamma10).*t;
h5 = h0 + V*sin(gamma5).*t;
h2 = h0 + V*sin(gamma2).*t;

plot(t, h10, 'r', 'LineWidth', 2);
hold on;
plot(t, h5, 'g', 'LineWidth', 2);
hold on;
plot(t, h2, 'b', 'LineWidth', 2);
hold off;

grid on;

xlabel('Time (s)');
ylabel('Altitude (m)');
title('Aircraft altitude');
