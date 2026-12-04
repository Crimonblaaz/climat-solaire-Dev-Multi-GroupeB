# Climat et énergie solaire

Projet de développement multiplateforme réalisé avec Flutter et Dart


## Fonctionnalités de l'application

1. Réchauffement climatique.
2. Production d'énergie solaire.
3. Rentabilité financière d'une installation photovoltaïque.
4. Risques de feux de forêt.

## Fonctionnalité 2 : Production solaire

### Source des données

Les données d'ensoleillement sont récupérées auprès de NASA POWER.

- API : https://power.larc.nasa.gov/
- Paramètre : ALLSKY_SFC_SW_DWN
- Unité : kWh/m²/jour
- Rayonnement solaire sur une surface horizontale
  en conditions réelles de ciel.
- Aucune clé API nécessaire.

### Hypothèses de calcul

- Rendement des panneaux photovoltaïques : 20 %.
- Ratio de performance : 80 %.
- Inclinaison des panneaux : 0° (surface horizontale).
- Nombre de jours par an : 365.

Ces hypothèses permettent de réaliser une estimation simplifiée
de la production annuelle d'électricité.

### Formules utilisées

Ensoleillement annuel (kWh/m²/an) :

    H = moyenne journalière × 365

Puissance crête (kWc), avec une irradiance de référence
de 1 kW/m² :

    P = surface × rendement

Production annuelle estimée (kWh/an) :

    E = H × P × ratio de performance

### Gestion du cache

Les réponses JSON de NASA POWER sont sauvegardées localement
avec SharedPreferences.

- Les données sont identifiées par la latitude et la longitude.
- La durée de validité du cache est fixée à 30 jours.
- Les données expirées ou invalides sont supprimées.
- Une notification de deux secondes informe l'utilisateur
  lorsque les données proviennent du cache.
- Les calculs peuvent fonctionner sans connexion Internet
  si les données du lieu sont déjà présentes dans le cache
  et encore valides.

### Comparaison avec PVGIS

Une comparaison a été réalisée le 4 décembre 2026 avec
PVGIS, outil de la Commission européenne.

Source : https://re.jrc.ec.europa.eu/pvg_tools/en/

#### Paramètres de comparaison

- Lieu : Orléans.
- Latitude : 47.9028.
- Longitude : 1.9093.
- Surface : 15 m².
- Puissance crête : 3 kWc.
- Inclinaison : 0°.
- Pertes système saisies dans PVGIS : 14 %.
- Technologie PVGIS : silicium cristallin.
- Base de rayonnement PVGIS : PVGIS-SARAH3.

#### Requête de vérification

```bash
curl "https://re.jrc.ec.europa.eu/api/v5_3/PVcalc?lat=47.9028&lon=1.9093&peakpower=3&loss=14&angle=0&aspect=0&outputformat=json"
```

#### Résultats

| Indicateur | Notre application | PVGIS |
|---|---:|---:|
| Puissance crête | 3 kWc | 3 kWc |
| Rayonnement annuel | 1257,68 kWh/m² | 1246,58 kWh/m² |
| Pertes totales | 20 % | 21,48 % |
| Production annuelle | 3018,43 kWh | 2936,47 kWh |

Différence de production annuelle : 81,96 kWh.

Écart relatif par rapport à PVGIS :

    (81,96 / 2936,47) × 100 = 2,79 %

#### Interprétation

Notre estimation est supérieure de 2,79 % à celle de PVGIS
pour cette installation à Orléans.

Cette différence peut notamment s'expliquer par :

- Les différentes sources de données météorologiques.
- Les périodes de référence :
  - NASA POWER : 2001 à 2025.
  - PVGIS : 2005 à 2023.
- L'utilisation d'un ratio de performance fixe dans notre application.
- La prise en compte de pertes supplémentaires par PVGIS,
  notamment celles liées à la température et à l'angle d'incidence.

Cette comparaison montre la cohérence de notre estimation
pour le cas étudié, mais ne garantit pas la même précision
pour toutes les installations.

### Tests automatisés

La fonctionnalité solaire dispose de 23 tests automatisés.

| Fichier | Nombre de tests |
|---|---:|
| calcul_solaire_test.dart | 6 |
| ensoleillement_test.dart | 5 |
| nasa_solaire_service_test.dart | 6 |
| cache_solaire_service_test.dart | 6 |
| Total | 23 |

Les réponses HTTP sont simulées avec MockClient afin
d'exécuter les tests sans requêtes réseau réelles.

Commande d'exécution des tests solaires :

```bash
flutter test test/calcul_solaire_test.dart test/ensoleillement_test.dart test/nasa_solaire_service_test.dart test/cache_solaire_service_test.dart
```

Résultat : 23 tests réussis.