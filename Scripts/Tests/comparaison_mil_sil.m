model = 'AeroPilot_TP13';
load_system(model);

bloc = [model '/FlightController'];

% Simulation MIL
set_param(bloc, 'SimulationMode', 'Normal');
outMIL = sim(model, 'StopTime', '200');

% Simulation SIL
set_param(bloc, 'SimulationMode', 'Software-in-the-loop (SIL)');
outSIL = sim(model, 'StopTime', '200');

% Comparaison des signaux
signals = {'ActualAltitude', 'TargetAltitude', 'PitchAngle', 'ElevatorAngle', 'Mode'};

for i = 1:length(signals)

    MIL = outMIL.logsout.getElement(signals{i}).Values;
    SIL = outSIL.logsout.getElement(signals{i}).Values;

    assert(isequal(MIL.Time(:), SIL.Time(:)));

    erreur = abs(MIL.Data(:) - SIL.Data(:));
    erreurMax = max(erreur);

    fprintf('%s : erreur max = %g\n', signals{i}, erreurMax);

end
