clear;
clc;
close all

%Exercice 1

Kp = 1 ;
num = [1.151 0.1774];
den = [1 0.739 0.921 0];
Temps = 100;
ConditionAngle = deg2rad(3);
G = tf(num, den);
A = feedback(Kp * G, 1);

figure;
[y, t] = step(A * ConditionAngle, Temps);

plot(t, rad2deg(y), "Linewidth", 2)
hold on;
yline(1);
grid on;
xlabel("Temps (s)");
ylabel("Représentation de l'angle (deg)");
title("Réponse de l'avion en boucle fermé.");

%Exercice 2

clear;
clc;

Kp = 1;
num = [1.151 0.1774];
den = [1 0.739 0.921 0];
G = tf(num, den);
A = feedback(Kp * G, 1);
p = pole(G)
z = zero(G)
po = pole(A)
zo = zero(A)

figure;

pzmap(G);
hold on;
pzmap(A);
legend("Boucle Ouverte", "Boucle Fermée");

grid on;



%Exercice 3

clear;
ConditionAngle = deg2rad(3);
num = [1.151 0.1774];
den = [1 0.739 0.921 0];
G = tf(num, den);
Temps = 100;
Tabl = [0.5, 1, 2, 5];
figure;
xlabel('Temps (s)');
ylabel("Représentation de l'angle (deg)");
hold on;
grid on;
yline(rad2deg(ConditionAngle), '--r', 'DisplayName', 'Consigne');
for elt = Tabl
    A = feedback(G*elt, 1);

    [y, t] = step(A * ConditionAngle, Temps);

    plot(t, rad2deg(y), "Linewidth", 2, "DisplayName", sprintf("Gain %f", elt));

end
legend show;



%Exercice 4

clear;
clc;
num = [1.151 0.1774];
den = [1 0.739 0.921 0];
G = tf(num, den);

Tabl = [0.5, 1, 2, 5];

TempsMontee = zeros(1,4);
TempsEtablissement = zeros (1,4);
Depassement = zeros(1,4);

for i= 1:length(Tabl)

    A = feedback(G*Tabl(i), 1);
    info = stepinfo(A);
    TempsMontee(i) = info.RiseTime;
    TempsEtablissement(i) = info.SettlingTime;
    Depassement(i) = info.Overshoot;
end


Resultats = table(Tabl', TempsMontee', TempsEtablissement', Depassement', 'VariableNames', {'Kp', 'TempsMontee', 'TempsEtablissement', 'Depassement'});

disp(Resultats);
