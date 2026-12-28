# Development history

The project evolved through TP0–TP16. The original files have been sorted by identifiable stage; early filenames do not reliably identify a single TP, so they are grouped without inventing their provenance. The final model is in [Modeles](../Modeles/AeroPilot_TP15.slx). The [TP11](../Scripts/Tests/AeroPilot_TP11.slx) and [TP13](../Scripts/Tests/AeroPilot_TP13.slx) models accompany their tests. See the [TP15 animation](../Scripts/visualiser_vol.m) and the [TP16 analysis](../Documents/Analyse_Impact.md).

| Stage | Work |
|---|---|
| TP0–4 | Longitudinal modelling, open/closed loop, proportional gains and step response |
| TP5–6 | P/PI/PD/PID, filtered derivative, disturbance rejection and stability |
| TP7–8 | Cascade altitude/pitch control, saturation, anti-windup, state-space representation |
| TP9–10 | Stateflow modes and altitude validity handling |
| TP11 | Automated MIL tests |
| TP12 | Referenced controller, C code generation |
| TP13 | Automated MIL/SIL comparison |
| TP14 | Interactive dashboard |
| TP15 | 3D replay |
| TP16 | Retrospective requirements and V-model, temporary CR-001 impact analysis |

Use the original model identifiers when running the historical stages. Avoid adding the TP tree recursively to the MATLAB path.
