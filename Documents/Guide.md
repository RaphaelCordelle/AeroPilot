# AeroPilot — Reference guide

## Reproduction

Start MATLAB in the AeroPilot root and run `initialiser`. This adds only the Modeles, Scripts and Scripts/Tests directories to the path. Do not use `addpath(genpath(pwd))`: historical models can conflict with the current controller.

- Final reference model: `Modeles/AeroPilot_TP15.slx`, with `Modeles/FlightController0.slx` (Normal simulation mode).
- The baseline is ±15°; `Scripts/Tests/non_regression.m` temporarily overrides the actuator and PID parameters to ±10° using SimulationInput.
- TP11 uses its original embedded controller rather than the referenced controller. TP13 uses `FlightController0`.
- Open the TP14 dashboard with `open_system(fullfile(pwd,'TP','TP14_Cockpit','AeroPilot_TP14.slx'))` after setup.
- Historical models should be opened individually in a fresh session or after closing other models. The shared variables A, B, C, D, Fe and Ts are initialized by setup; earlier exercises may require their own parameters.
- The ERT build and SIL require Embedded Coder, Simulink Coder, MATLAB Coder and a supported configured compiler (MinGW-w64 was used in the original project).

## Visuals

Run `exporter_graphiques` to generate `Documents/Images/Altitude_et_modes.png` and `Documents/Images/Comparaison_CR001.png`. Run `visualiser_vol` to display the real 3D animation. The README frame was extracted from the original demo at approximately 48 s (simulation time 279.6 s). The selected original TP16 plot is stored separately as `Images/Non_regression_TP16.png`; optional generated plots are not part of the curated README images. The [recorded demonstration](Images/AeroPilot_Demo.mp4) covers 320 s of simulated flight in 55 s. Setting `exportVideo = true` exports a new video to the MATLAB temporary directory.

## Checks to repeat

Run `tests_mil`, `comparaison_mil_sil`, `non_regression` and inspect their console results. Historical evidence is documented in Tests.csv. The numerical results below refer to the original campaigns. The published models have anonymized author metadata.

## Historical verification results

The results refer to the original test scenarios.

| Test | Result | Criterion |
|---|---|---|
| T01 | PASS | Final altitude error ≤ 2 m |
| T02 | PASS | Max absolute elevator ≤ 15° |
| T03 | PASS | First degraded mode at 50 s ± 0.02 s |
| T04 | PASS | First exit from degraded mode at 112 s ± 0.02 s |
| T05 | PASS | Mode 0 and zero elevator (1e-9 rad tolerance) from 80.02 s |
| EQ01 | Zero measured differences | Exact time grids; actual altitude, target altitude, pitch, elevator and mode over 200 s |

CR-001: temporary ±15° to ±10° limit; final altitude error 0.04 m for both (rounded); maximum trajectory difference 0.3242 m. Fault detection/recovery timing and mode sequence unchanged; Altitude Hold 20 ms earlier. T05 not repeated.

See the [test register](Tests.csv), [traceability matrix](Matrice_Tracabilite.csv) and [change impact analysis](Analyse_Impact.md).

## Cockpit and mode management

The [TP14 dashboard](../TP/TP14_Cockpit/AeroPilot_TP14.slx) provides AP and ALT switches, an altitude setpoint and a simulated sensor fault command. The [Stateflow diagram](Images/Stateflow.png) shows how the controller switches between pitch control, altitude capture, altitude hold and degraded operation.

## Interactive mode log

![TP14 ModeMonitoring scope for an interactive 200 s scenario](Images/Modes_Stateflow.png)

Mode IDs: 0 = Standby, 1 = Pitch Hold, 2 = Altitude Capture, 3 = Altitude Hold, 4 = Degraded. This is a separate interactive TP14 scenario, not the TP11/TP16 fault timing verification.

## Sources and dependencies

The longitudinal state-space model and transfer function are based on the [Aircraft Pitch tutorial](https://ctms.engin.umich.edu/CTMS/index.php?example=AircraftPitch&section=SystemModeling) from Control Tutorials for MATLAB and Simulink (CTMS), originally developed by Dawn Tilbury (University of Michigan) and Bill Messner (Carnegie Mellon University), with contributions from Rick Hill and the CTMS team.

See the [CTMS credits and terms](https://ctms.engin.umich.edu/CTMS/index.php?aux=About_Tutorials) for the original material. This repository grants no license for third-party components. MATLAB, Simulink, Stateflow and the Coder products are separate dependencies. The repository includes project models and scripts only, with generated C, build products, reports and vendor libraries excluded.
