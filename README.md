# AeroPilot

AeroPilot is a personal, non-commercial educational project exploring longitudinal flight control in MATLAB, Simulink and Stateflow. It simulates altitude and pitch control, flight-mode transitions and recovery from a sensor fault. It is intended solely for simulation and must never be used for real aviation.

[Watch the 55-second flight replay](Documents/Images/AeroPilot_Demo.mp4) · [Final simulation model](Modeles/AeroPilot_TP15.slx) · [Verification results](Documents/Guide.md#historical-verification-results)

![AeroPilot 3D flight replay with recorded altitude tracking and telemetry](Documents/Images/Vol_3D.png)

*TP15 flight replay at 279.6 s, during Altitude Capture after fault recovery. The visualization replays simulation results.*

## Key results

| Item | Observed result |
|---|---|
| Automated MIL tests (TP11) | 5/5 passed in the original campaign |
| MIL/SIL comparison (TP13) | Zero maximum absolute difference across five signals, over 200 s |
| Controller | Discrete pitch PID, 50 Hz nominal rate |
| System engineering | 9 requirements and a test traceability matrix |
| Change request CR-001 (TP16) | Elevator limit reduced from ±15° to ±10° (33.3%) in an experimental configuration |

Each result applies to the model version and scenario shown.

## Architecture

![Modular Simulink architecture with the referenced flight controller, sensors and aircraft dynamics](Documents/Images/Architecture_Simulink.png)

*TP14 architecture: the referenced flight controller is separated from the simulated aircraft, actuator, sensors and environment.*

The outer altitude loop provides a pitch reference limited to ±5°. The inner pitch loop commands an elevator limited to ±15°. A PD controller initially performed well in nominal tests, but a permanent disturbance revealed steady-state error; integral action was restored with anti-windup.

[Stateflow](Documents/Images/Stateflow.png) manages Standby, Pitch Hold, Altitude Capture, Altitude Hold and Degraded modes. An invalid altitude measurement triggers degraded operation, with recovery when the measurement and transition conditions allow it.

The [recorded mode changes](Documents/Guide.md#interactive-mode-log) illustrate all five modes. The [interactive dashboard](TP/TP14_Cockpit/AeroPilot_TP14.slx) supports manual test inputs. A separate [3D flight replay](Scripts/visualiser_vol.m) animates logged altitude, pitch, elevator and mode data; AI assistance was used for its advanced graphics and aircraft geometry.

## C code and verification

The controller was isolated in the referenced model [FlightController0](Modeles/FlightController0.slx). I generated C code with Embedded Coder (`ert.tlc`) and compiled it for software-in-the-loop (SIL) execution on a PC. **The generated code is deliberately excluded from this repository**, along with build products and generated reports.

The [model-in-the-loop (MIL) tests](Scripts/Tests/tests_mil.m) in TP11 checked final altitude error, elevator limits, degraded-mode entry and exit, and autopilot disengagement. The [TP13 comparison](Scripts/Tests/comparaison_mil_sil.m) covered actual altitude, target altitude, pitch, elevator and mode at identical time samples. Their measured maximum absolute differences were zero for that scenario.

## Systems engineering and change management

The [V-model documentation](Documents/Cycle_en_V.md) retrospectively connects the need, requirements, architecture and verification. The [requirements](Documents/Exigences.csv), [test register](Documents/Tests.csv) and [traceability matrix](Documents/Matrice_Tracabilite.csv) distinguish tested, partially covered and unverified requirements.

For [CR-001](Documents/Analyse_Impact.md), impact analysis preceded a temporary change to actuator and PID saturation limits. Across two 200 s simulations, final altitude error remained 0.04 m (rounded), maximum trajectory difference was 0.3242 m, and fault detection and recovery remained unchanged. The mode sequence was identical; Altitude Hold started 20 ms earlier. Autopilot disengagement was not retested, and the baseline remains ±15°.

![CR-001 comparison of altitude and elevator commands at 15-degree and 10-degree limits](Documents/Images/Non_regression_TP16.png)

*Recorded TP16 trajectories and elevator commands for the baseline and temporary saturation change.*

## Run locally

From the repository root in MATLAB R2026b:

```matlab
initialiser
simuler                 % nominal 200 s
tests_mil               % TP11 MIL tests
comparaison_mil_sil      % TP13 MIL/SIL comparison
generer_code_c           % local Embedded Coder build
visualiser_vol           % TP15 flight replay
non_regression           % TP16 temporary CR-001 change
exporter_graphiques      % optional simulation plots
```

Run each command separately after setup. Local builds and simulation caches go into `build/`. See [reproduction notes](Documents/Guide.md#reproduction) and [development history](TP/README.md).

## Scope and dependencies

The simplified model assumes a constant airspeed of 70 m/s. Verification covered simulation on a PC. MATLAB, Simulink and Stateflow are required; code generation and SIL additionally require the relevant Coder products and a configured C compiler. Historical control studies use Control System Toolbox.

Aircraft pitch dynamics are based on [CTMS — Aircraft Pitch: System Modeling](https://ctms.engin.umich.edu/CTMS/index.php?example=AircraftPitch&section=SystemModeling). See [source attribution and dependencies](Documents/Guide.md#sources-and-dependencies).
