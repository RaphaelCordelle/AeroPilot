model = 'AeroPilot_TP15';

actuator = [model '/Actuator/ElevatorLimits'];
pid = 'FlightController0/PitchController';

% Simulation de référence
outRef = sim(model, 'StopTime', '200');

% Modification temporaire
scenario = Simulink.SimulationInput(model);

scenario = scenario.setBlockParameter(actuator, 'UpperLimit', 'pi/18');
scenario = scenario.setBlockParameter(actuator, 'LowerLimit', '-pi/18');

scenario = scenario.setBlockParameter(pid, 'UpperSaturationLimit', 'pi/18');
scenario = scenario.setBlockParameter(pid, 'LowerSaturationLimit', '-pi/18');

scenario = scenario.setModelParameter('StopTime', '200');

% Simulation avec les nouvelles limites
outMod = sim(scenario);

altitudeAvant = outRef.logsout.getElement('ActualAltitude').Values;
altitudeApres = outMod.logsout.getElement('ActualAltitude').Values;

gouverneAvant = outRef.logsout.getElement('ElevatorAngle').Values;
gouverneApres = outMod.logsout.getElement('ElevatorAngle').Values;

consigneAvant = outRef.logsout.getElement('TargetAltitude').Values;
consigneApres = outMod.logsout.getElement('TargetAltitude').Values;

erreurAvant = abs(altitudeAvant.Data(end) - consigneAvant.Data(end));
erreurApres = abs(altitudeApres.Data(end) - consigneApres.Data(end));

angleMaxAvant = max(abs(rad2deg(gouverneAvant.Data)));
angleMaxApres = max(abs(rad2deg(gouverneApres.Data)));

fprintf("Avant : erreur = %.2f m, gouverne max = %.4f deg\n", erreurAvant, angleMaxAvant);
fprintf("Apres : erreur = %.2f m, gouverne max = %.4f deg\n", erreurApres, angleMaxApres);

figure;

subplot(2,1,1);
plot(altitudeAvant.Time, altitudeAvant.Data, altitudeApres.Time, altitudeApres.Data);
legend('Limite 15°', 'Limite 10°');
ylabel('Altitude (m)');
grid on;

subplot(2,1,2);
plot(gouverneAvant.Time, rad2deg(gouverneAvant.Data), gouverneApres.Time, rad2deg(gouverneApres.Data));
legend('Limite 15°', 'Limite 10°');
ylabel('Gouverne (deg)');
xlabel('Temps (s)');
grid on;

assert(isequal(altitudeAvant.Time(:), altitudeApres.Time(:)));

differenceMax = max(abs(altitudeAvant.Data(:) - altitudeApres.Data(:)));

fprintf("Difference maximale d'altitude : %.4f m\n", differenceMax);

modeAvant = outRef.logsout.getElement('Mode').Values;
modeApres = outMod.logsout.getElement('Mode').Values;

assert(isequal(modeAvant.Time(:), modeApres.Time(:)));

if isequal(modeAvant.Data(:), modeApres.Data(:))
    disp("Modes de fonctionnement identiques");
else
    disp("Difference detectee dans les modes");
end

differenceAvant = diff(modeAvant.Data(:));
changementsAvant = find(differenceAvant ~= 0);
transitionsAvant = [1; changementsAvant + 1];

differenceApres = diff(modeApres.Data(:));
changementsApres = find(differenceApres ~= 0);
transitionsApres = [1; changementsApres + 1];

disp("Transitions avant modification");
disp(table(modeAvant.Time(transitionsAvant), modeAvant.Data(transitionsAvant)));

disp("Transitions apres modification");
disp(table(modeApres.Time(transitionsApres), modeApres.Data(transitionsApres)));
