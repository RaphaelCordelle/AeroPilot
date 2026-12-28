%Exercice  1
clear;
clc;

num = [1.151 0.1774];
den = [1 0.739 0.921 0];

G = tf(num, den);
Kp = 3;
Ki = 0.3;
Kd = 2;
Temps = 100;
N = 10;
Tf = 1/N;

C = pid(Kp, Ki, Kd, Tf);
degre = deg2rad(3);
A = feedback(C * G, 1);


[y, t] = step(A * degre, Temps);
plot(t, rad2deg(y), 'LineWidth', 2);

grid on;

xlabel('Temps (s)');
yline(3);
ylabel("Représentation de l'angle (deg)");
title("Réponse de l'avion avec PID");
info  = stepinfo(A);
TempsMontee = info.RiseTime;
TempsEtablissement = info.SettlingTime;
Depassement = info.Overshoot;
disp(info);

%Exercice  2
clear;
clc;

Gains = [3 0 0; 3 0.3 0; 3 0 2; 3 0.3 2];

Noms = ["P", "PI", "PD", "PID"];

N = 10;
Tf = 1/N;

num = [1.151 0.1774];
den = [1 0.739 0.921 0];
Temps = 100;
G = tf(num, den);
Degre = deg2rad(3);
figure;
hold on;
grid on;

TempsMontee = zeros(1,4);
TempsEtablissement = zeros(1,4);
Depassement = zeros(1,4);

for i= 1: 4
    PID = pid(Gains(i, 1), Gains(i,2), Gains(i,3), Tf);
    A = feedback(G * PID, 1);
    [y, t] = step(A * Degre, Temps);
    plot(t, rad2deg(y), "LineWidth", 2, "DisplayName", Noms(i));

    info = stepinfo(A);
    TempsMontee(i) = info.RiseTime;
    TempsEtablissement (i) = info.SettlingTime;
    Depassement (i) = info.Overshoot;

end
pole(A)
dcgain(A)
stepinfo(y, t, Degre)

Resultats = table(Noms', TempsMontee', TempsEtablissement', Depassement', 'VariableNames', {'Correcteur', 'TempsMontee', 'TempsEtablissement', 'Depassement'});disp(Resultats);
xlabel('Temps (s)');
ylabel('Angle de tangage (deg)');
title('Comparaison des correcteurs');
yline(3, '--r', 'DisplayName', 'Consigne');
legend show;
hold off;

%Exercice 3

clear;
clc;

Types = ["P", "PI", "PDF", "PIDF"];
Tf = zeros(1,4);
TempsMontee = zeros(1,4);
TempsEtablissement = zeros(1,4);
Depassement = zeros(1,4);

num = [1.151 0.1774];
den = [1 0.739 0.921 0];
Temps = 100;
G = tf(num, den);
Degre = deg2rad(3);


Kp = zeros(1,4);
Ki = zeros(1,4);
Kd = zeros(1,4);

figure;
hold on;
grid on;
for i= 1: 4
    PID = pidtune(G, Types(i));
    A = feedback(PID * G, 1);
    [y, t] = step(A * Degre, Temps);
    plot(t, rad2deg(y), "LineWidth", 2, "DisplayName", Types(i))
    Kp(i)= PID.Kp;
    Ki(i) = PID.Ki;
    Kd(i) = PID.Kd;
    Tf(i) = PID.Tf;
    info = stepinfo(y, t, Degre);
    TempsMontee(i) = info.RiseTime;
    TempsEtablissement(i) = info.SettlingTime;
    Depassement(i) = info.Overshoot;

end
xlabel('Temps (s)');
ylabel('Angle de tangage (deg)');
title('Comparaison des correcteurs optimisés');
yline(3, '--r', 'DisplayName', 'Consigne');
legend show;
hold off;
Resultats = table(Types', Kp', Ki', Kd', Tf', TempsMontee', TempsEtablissement', Depassement', 'VariableNames', {'Correcteur', 'Kp', 'Ki', 'Kd', 'Tf', 'TempsMontee', 'TempsEtablissement', 'Depassement'});
disp(Resultats);
