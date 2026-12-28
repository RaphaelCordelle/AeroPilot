Fe = 50;
Ts = 1/Fe;

% A : Dynamique de l'avion
A = [-0.313   56.7    0;
    -0.0139  -0.426   0;
    0        56.7    0];

% B : Influence de la gouverne
B = [0.232;
    0.0203;
    0];

% C : Recuperation du tangage uniquement
C = [0 0 1];

% D : Transmission directe
D = 0;

%Simulation

model = 'AeroPilot_TP11';
out = sim(model, 'StopTime', '200');
logs = out.logsout;

%T01 - Suivi d'altitude

altitudeVoulue = logs.getElement('TargetAltitude').Values.Data(end);
altitudeFinale = logs.getElement('ActualAltitude').Values.Data(end);

erreur = abs(altitudeFinale - altitudeVoulue);

if erreur <= 2
    disp("T01 - Altitude tracking : PASS");
else
    disp("T01 - Altitude tracking : FAIL");
end

%T02 - Limites de la gouverne

Angle = max(abs(rad2deg(logs.getElement('ElevatorAngle').Values.Data)));

if Angle <= 15
    disp("T02 - Elevator limits : PASS");
else
    disp("T02 - Elevator limits : FAIL");
end

%T03 - Detection de panne

Mode = logs.getElement('Mode').Values.Data;
TempsMode = logs.getElement('Mode').Values.Time;

Passage4 = find(Mode == 4, 1, 'first');

if ~isempty(Passage4) && abs(TempsMode(Passage4) - 50) <= 0.02
    disp("T03 - Fault detection : PASS");
else
    disp("T03 - Fault detection : FAIL");
end

% T04 - Fault recovery

RetourNormal = [];

if ~isempty(Passage4)
    RetourNormal = find(Mode ~= 4 & TempsMode > TempsMode(Passage4), 1, 'first');
end

if ~isempty(RetourNormal) && abs(TempsMode(RetourNormal) - 112) <= 0.02
    disp("T04 - Fault recovery : PASS");
else
    disp("T04 - Fault recovery : FAIL");
end

%T05 - Desactivation du pilote automatique

scenario = Simulink.SimulationInput(model);

bloc = [model '/FlightController/APEnableStep'];

scenario = scenario.setBlockParameter(bloc, 'Time', '80');
scenario = scenario.setBlockParameter(bloc, 'Before', '1');
scenario = scenario.setBlockParameter(bloc, 'After', '0');
scenario = scenario.setModelParameter('StopTime', '200');

out2 = sim(scenario);
logs2 = out2.logsout;
Mode2 = logs2.getElement('Mode').Values.Data;
TempsMode2 = logs2.getElement('Mode').Values.Time;
Gouverne2 = logs2.getElement('ElevatorAngle').Values.Data;
TempsGouverne2 = logs2.getElement('ElevatorAngle').Values.Time;
ModesApres = Mode2(TempsMode2 >= 80.02);
GouverneApres = Gouverne2(TempsGouverne2 >= 80.02);

if ~isempty(ModesApres) && ~isempty(GouverneApres) && all(ModesApres == 0) && all(abs(GouverneApres) <= 1e-9)

    disp("T05 - Autopilot disengagement : PASS");
else
    disp("T05 - Autopilot disengagement : FAIL");
end
