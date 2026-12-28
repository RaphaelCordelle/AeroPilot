% Generate code locally; generated files are excluded from this repository.
load_system('FlightController0');
assert(strcmp(get_param('FlightController0','SystemTargetFile'),'ert.tlc'), ...
    'Expected Embedded Coder ERT target.');
slbuild('FlightController0');
