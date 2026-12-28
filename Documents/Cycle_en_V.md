# Cycle en V

En fin de projet, j'ai repris AeroPilot en suivant les différentes étapes du cycle en V afin de comprendre comment un système est spécifié, développé et vérifié en entreprise.

## Besoin et conception

L'objectif est de maintenir automatiquement une altitude ou un tangage de consigne pour faciliter le pilotage.

J'ai défini 9 exigences fonctionnelles et non fonctionnelles, puis je les ai associées aux sous-systèmes concernés dans le [référentiel d'exigences](Exigences.csv).

Le système repose sur une architecture modulaire, deux boucles d'asservissement et une gestion des modes sous Stateflow. Le contrôleur a ensuite été isolé pour permettre la génération de code C avec Embedded Coder.

## Vérification et validation

Les 5 tests MIL ont été réalisés pour vérifier le suivi d'altitude, les limites de la gouverne, la détection de panne, la récupération et le désengagement du pilote automatique. Les 5 tests sont passés.

Une comparaison MIL/SIL a également été réalisée sur 200 s, avec un écart nul sur les 5 signaux comparés entre le modèle et le code C compilé.

La [liste des tests](Tests.csv) et la [matrice de traçabilité](Matrice_Tracabilite.csv) permettent de retrouver les exigences vérifiées, les résultats et les limites des tests.

Le cockpit et la visualisation 3D permettent d'observer le fonctionnement du système dans différents scénarios. La validation reste limitée à la simulation.

## Analyse d'impact et non-régression

Pour mettre en pratique cette démarche, j'ai simulé une demande de modification des limites de la gouverne de ±15° à ±10°.

Avant de modifier les paramètres, j'ai identifié les blocs et les tests concernés. J'ai ensuite comparé deux simulations pour vérifier si ce changement avait dégradé le fonctionnement du système.

L'erreur finale reste de 0,04 m et l'écart maximal entre les deux trajectoires est de 0,3242 m. Aucune régression significative n'a été observée sur les fonctions testées.

Les résultats sont détaillés dans [l'analyse d'impact CR-001](Analyse_Impact.md).

Le cycle en V a été appliqué après le développement initial du projet. Aucun essai sur calculateur physique ni aucune qualification industrielle n'ont été réalisés.
