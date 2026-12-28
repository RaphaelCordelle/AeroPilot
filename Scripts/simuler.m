% Nominal simulation of the final aircraft model.
model = 'AeroPilot_TP15';
load_system(model);
set_param([model '/FlightController'],'SimulationMode','Normal');
out = sim(model,'StopTime','200');
