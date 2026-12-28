num = [1.151 0.1774];
denum = [1 0.739 0.921 0];
G = tf(num, denum);
Kp = 3;
Ki = 0.3;
Kd = 2;
N = 10;
Tf = 1/N;
C = pid(Kp, Ki, Kd, Tf);
L = C * G;
margin(L)
figure;
bode(G);
grid on;

title('Diagramme de Bode de G')
