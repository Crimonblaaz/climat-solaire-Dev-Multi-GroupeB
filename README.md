# Climat et énergie solaire

Application Flutter qui, pour un lieu choisi, montre le réchauffement climatique, la production d'un panneau solaire, la rentabilité d'une installation et les feux de forêt récents.

## Lancer l'application

```bash
flutter pub get
flutter run -d edge
```

Seul l'onglet Feux a besoin d'une clé :
1. demander sur https://firms.modaps.eosdis.nasa.gov/api/map_key/ (arrive par mail).
2. ouvrir l'onglet Feux, coller la clé dans le champ « Clé FIRMS », appuyer sur « Enregistrer ».

La clé est gardée sur l'appareil uniquement, jamais dans le dépôt.

## Choisir un lieu

- Loupe : recherche par nom.
- Icône carte : appui long sur la carte.
- Menu : lieux favoris, gardés sur l'appareil.

Quand le lieu change, tous les onglets se mettent à jour. Au démarrage, le lieu par défaut est Orléans.

## API utilisées

| API | Utilisée pour |
|---|---|
| Nominatim (OpenStreetMap) | Recherche de lieux |
| NASA POWER | Températures et ensoleillement | 
| NASA FIRMS | Détections de feux (satellite MODIS) |
| CRE (data.gouv.fr) | Prix du kWh |
| OpenStreetMap | Fonds de carte |


## Hypothèses de calcul

**Climat.** On utilise la moyenne annuelle de NASA POWER (le mois 13). La valeur `-999.0` veut dire donnée manquante : l'année est ignorée. L'écart de réchauffement compare la moyenne des 10 dernières années à celle des 10 premières (au moins 20 années). On a choisi cette mesure parce qu'elle est simple et qu'elle lisse les variations d'une année à l'autre.

**Solaire.** Rendement des panneaux 20 %, ratio de performance 80 % (les 20 % restants sont les pertes), inclinaison 0°, 365 jours.
- Ensoleillement annuel = moyenne journalière × 365
- Puissance crête (kWc) = surface × 0,20
- Production annuelle = ensoleillement × puissance crête × 0,8

À Orléans, on trouve 2,79 % d'écart avec l'outil PVGIS de la Commission européenne.

**Rentabilité.** Coût de référence 2500 €/kWc, autoconsommation 50 % (modifiable), prix du kWh récupéré auprès de la CRE (tarif réglementé 6 kVA), rachat du surplus 0,011 €/kWh.
- Économies = énergie autoconsommée × prix du kWh
- Revenus = énergie revendue × 0,011
- Temps de retour = coût ÷ (économies + revenus)

Le prix de l'électricité et le tarif de rachat sont supposés constants, sans aides ni frais d'entretien. Ce sont les tarifs français, quel que soit le lieu.

**Feux.** On cherche dans un carré de 50 km de rayon autour du lieu. FIRMS limite les requêtes à 5 jours, donc une période de 15 jours fait 3 requêtes. Une détection satellite n'est pas forcément un incendie.

## Cache

Les données NASA POWER sont gardées 30 jours sur l'appareil. Un message prévient quand elles viennent du cache. Les favoris et le cache fonctionnent sans internet.

## Tests

```bash
flutter test
```

Les lectures de réponses d'API sont testées avec `MockClient` : NASA POWER, FIRMS, Nominatim, CRE. Les calculs, le cache et les favoris ont aussi leurs tests.

