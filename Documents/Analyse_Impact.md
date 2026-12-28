# CR-001 - Modification des limites de la gouverne

## Demande de modification

Je cherche à voir si le pilote automatique fonctionne toujours correctement en réduisant les limites de la gouverne de ±15° à ±10°.

L'exigence REQ-NF02 est modifiée pour l'essai. Les autres exigences restent inchangées.

## Analyse d'impact

- Actuator : modifier les bornes du bloc ElevatorLimits.
- FlightController : modifier les limites internes du PID pour garder un anti-windup cohérent avec l'actionneur.
- AircraftDynamics : une commande de gouverne plus faible peut modifier la réponse en tangage et en altitude.
- ModeManager : les écarts de trajectoire peuvent modifier les instants de transition.
- Tests : adapter le seuil du test de gouverne et contrôler les autres comportements.

## Essai

Deux simulations de 200 s ont été réalisées sur AeroPilot_TP15 avec le même scénario. Le script [non_regression.m](../Scripts/Tests/non_regression.m) utilise Simulink.SimulationInput pour appliquer temporairement les deux nouvelles saturations. Les signaux comparés sont enregistrés aux mêmes instants.

Les critères déjà définis sont une erreur finale d'altitude ≤ 2 m, un braquage ≤ 10° pour la variante, une détection de panne à 50 s et une sortie du mode dégradé à 112 s (tolérance de 20 ms pour les deux transitions). Le désengagement nécessite un autre scénario.

## Résultats

| Mesure | Avant (±15°) | Après (±10°) |
|---|---:|---:|
| Erreur finale d'altitude | 0,04 m | 0,04 m |
| Braquage maximal affiché | 15,0000° | 10,0000° |
| Entrée en mode dégradé | 50 s | 50 s |
| Sortie du mode dégradé | 112 s | 112 s |
| Passage en Altitude Hold | 141 s | 140,98 s |

L'écart maximal entre les deux trajectoires est de 0,3242 m. Les courbes d'altitude sont quasiment superposées, alors que le pic de braquage a bien été réduit.

Les transitions Stateflow suivent la même séquence de modes (0, 1, 2, 4, 1, 2, 3). Le passage en Altitude Hold se fait 20 ms plus tôt, soit un pas de calcul. Aucune exigence définie n'impose un passage à 141 s exactement.

## Conclusion

La réduction du braquage a peu d'influence sur la trajectoire dans ce scénario. Aucune régression significative n'a été observée sur les fonctions étudiées.

Le test de désengagement T05 n'a pas été rejoué. Les valeurs d'angle sont rapportées à la précision affichée et l'essai ne couvre pas toutes les conditions de vol.

La modification reste expérimentale. Le modèle d'origine (±15°) est conservé.
