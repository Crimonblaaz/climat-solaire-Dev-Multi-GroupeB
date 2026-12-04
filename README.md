# Climat et énergie solaire

Projet de développement multiplateforme réalisé avec Flutter et Dart.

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

### Partage des résultats avec Provider

Les résultats de la production solaire sont enregistrés
dans le modèle ProductionSolaireModele.

Ce modèle utilise ChangeNotifier et Provider pour partager :

- Le lieu du calcul.
- La surface des panneaux.
- La puissance crête.
- L'ensoleillement annuel.
- La production annuelle estimée.

La fonctionnalité Rentabilité utilise directement ces résultats.

L'utilisateur n'a donc pas besoin de saisir une deuxième fois
la surface des panneaux ou la production annuelle.

Les résultats d'un autre lieu ne sont pas utilisés pour
calculer la rentabilité du lieu actuellement sélectionné.

## Fonctionnalité 3 : Rentabilité financière

### Objectif

Cette fonctionnalité estime les économies annuelles,
les revenus de la vente du surplus photovoltaïque
et le temps de retour sur investissement.

Elle utilise la production annuelle calculée dans
la fonctionnalité 2 et les paramètres financiers
renseignés par l'utilisateur.

### Sources des données financières

#### Prix de l'électricité

Le prix de l'électricité est récupéré dynamiquement
auprès de la Commission de régulation de l'énergie (CRE).

Source :

https://www.data.gouv.fr/datasets/5d31900f8b4c41338237ac8f/

Le tarif retenu correspond à :

- Tarif réglementé résidentiel français.
- Option Base.
- Puissance souscrite de 6 kVA.
- Prix variable TTC, exprimé en euros par kWh.
- Champ PART_VARIABLE_TTC.

Le prix de l'abonnement fixe n'est pas inclus dans
les économies calculées.

L'application utilise l'API tabulaire de data.gouv.fr
pour récupérer les données au format JSON.

Aucune clé API n'est nécessaire.

#### Requête de vérification

```bash
curl "https://tabular-api.data.gouv.fr/api/resources/c13d05e5-9e55-4d03-bf7e-042a2ade7e49/data/?P_SOUSCRITE__exact=6&page_size=100"
```

Le prix observé le 4 décembre 2026 est de 0,2001 €/kWh TTC.

Le fichier CSV original indique une date de début
d'application au 1er août 2026.

Source CSV :

https://www.cre.fr/fileadmin/Documents/Open_data/Marches_de_detail/Option_Base.csv

#### Limite concernant les dates de l'API tabulaire

Une anomalie de conversion des dates a été observée
lors de la comparaison du CSV original et de l'API tabulaire.

Par exemple :

- Date du CSV original : 01/08/2026.
- Date retournée par l'API tabulaire : 2026-01-08.

Pour éviter une sélection incorrecte fondée sur cette date,
le service recherche un tarif de 6 kVA dont la date de fin
est absente et dont le prix est strictement positif et fini.

Si aucun tarif valide ou plusieurs tarifs valides sont trouvés,
le service signale une erreur.

Cette méthode fonctionne avec les données observées lors
des tests, mais ne garantit pas la sélection du tarif en vigueur
si la structure des données évolue ou si un tarif futur
sans date de fin est publié.

#### Tarif de rachat du surplus photovoltaïque

Le tarif de référence retenu est de 0,011 €/kWh hors TVA.

Source : article 8 de l'arrêté du 6 octobre 2021,
modifié par l'arrêté du 1er juin 2026.

https://www.legifrance.gouv.fr/codes/article_lc/LEGIARTI000054206561/2026-06-05

Date de vérification : 4 décembre 2026.

Ce tarif concerne les installations éligibles
au dispositif réglementaire français.

Le texte prévoit une indexation annuelle de 2 %,
qui n'est pas intégrée dans notre simulation.

Le dispositif prévoit également un plafond annuel
d'énergie rémunérée correspondant à la puissance
installée multipliée par 1600 heures.

Source : article 9.

https://www.legifrance.gouv.fr/codes/article_lc/LEGIARTI000054206566/2026-06-05

Ce plafond n'est pas appliqué dans notre modèle simplifié.

Le tarif de rachat est utilisé comme une hypothèse
financière et non comme une garantie d'éligibilité.

Source complémentaire sur l'autoconsommation
et l'évaluation économique :

https://evaluer-mon-devis.photovoltaique.info/

La page tarifaire principale de Photovoltaique.info
n'a pas pu être consultée lors de la vérification.
Le texte réglementaire officiel a donc été utilisé.

#### Coût de l'installation

Le coût de référence est fixé à 2500 €/kWc.

Cette valeur correspond à l'exemple proposé
dans le sujet du projet pour une installation
résidentielle de 3 kWc en 2026.

Une source complémentaire publiée en 2026 présente
des coûts indicatifs de 6000 à 8000 € pour une
installation de 3 kWc sans batterie.

Source consultée le 4 décembre 2026 :

https://selectra.info/energie/solaire/installation

Le coût de référence de notre installation de 3 kWc
est donc estimé à 7500 €.

Le coût est supposé proportionnel à la puissance crête.

Cette hypothèse est simplifiée et ne représente pas
nécessairement le prix réel d'une installation.

L'utilisateur peut remplacer le coût estimé
par le montant de son propre devis.

#### Taux d'autoconsommation

Le taux d'autoconsommation représente la proportion
de l'électricité produite qui est consommée directement.

Sa valeur initiale est fixée à 50 %.

Cette valeur est une hypothèse de simulation,
et non une moyenne officielle.

L'utilisateur peut modifier ce taux entre 0 et 100 %.

### Constantes financières

Les constantes sont regroupées dans le fichier :

    lib/calculs/constantes_rentabilite.dart

| Constante | Valeur |
|---|---:|
| coutInstallationParKwc | 2500.0 |
| tarifRachatSurplus | 0.011 |
| tauxAutoconsommationParDefaut | 0.50 |

Ces constantes sont séparées de l'interface graphique.

### Formules utilisées

Les fonctions de calcul sont regroupées dans :

    lib/calculs/calcul_rentabilite.dart

Elles sont indépendantes de Flutter et des appels réseau.

#### Coût estimé de l'installation

    C = puissance crête × coût par kWc

#### Énergie autoconsommée

    E_auto = production annuelle × taux d'autoconsommation

Le taux est exprimé sous forme décimale dans les calculs.

Par exemple, 50 % correspond à 0,50.

#### Énergie revendue

    E_revente = production annuelle - E_auto

#### Économies annuelles

    Economies = E_auto × prix du kWh TTC

#### Revenus annuels de la revente

    Revenus = E_revente × tarif de rachat

#### Gain annuel total

    Gain = Economies + Revenus

#### Temps de retour sur investissement

    Temps de retour = coût de l'installation / Gain

Le résultat est exprimé en années.

Si le gain annuel est nul ou négatif,
la fonction retourne null pour éviter une division par zéro
et signaler l'absence de temps de retour calculable.

### Exemple de simulation à Orléans

| Paramètre | Valeur |
|---|---:|
| Surface des panneaux | 15 m² |
| Puissance crête | 3 kWc |
| Production annuelle | 3018,43 kWh |
| Coût de l'installation | 7500 € |
| Taux d'autoconsommation | 50 % |
| Prix du kWh TTC | 0,2001 € |
| Tarif de rachat supposé | 0,011 € |

Résultats :

| Indicateur | Valeur approximative |
|---|---:|
| Énergie autoconsommée | 1509,22 kWh/an |
| Énergie revendue | 1509,22 kWh/an |
| Économies annuelles | 301,99 €/an |
| Revenus de la revente | 16,60 €/an |
| Gain annuel estimé | 318,60 €/an |
| Temps de retour théorique | 23,54 ans |

Les résultats sont arrondis uniquement pour l'affichage.

### Interface utilisateur

L'écran de rentabilité permet :

- D'afficher le lieu sélectionné.
- De récupérer les résultats de la production solaire.
- De modifier le coût du devis.
- De restaurer le coût de référence.
- De modifier le taux d'autoconsommation.
- De récupérer le prix du kWh auprès de la CRE.
- D'afficher les résultats financiers.
- De consulter les sources et les hypothèses.

### Gestion des erreurs

L'application vérifie :

- La disponibilité d'une production solaire pour le lieu.
- La validité du coût du devis.
- La validité du taux d'autoconsommation.
- La présence d'un tarif électrique valide.
- Les erreurs de connexion à l'API.
- La cohérence du lieu et de la production après
  la récupération du tarif.

Un indicateur de chargement est affiché pendant
la récupération du tarif électrique.

En cas d'erreur réseau, l'utilisateur peut relancer
le calcul.

### Limites de la simulation financière

La simulation repose sur plusieurs simplifications :

- Prix de l'électricité constant pendant la durée simulée.
- Tarif de rachat constant, sans indexation annuelle.
- Production annuelle supposée constante.
- Absence de dégradation des panneaux.
- Absence de frais d'entretien et de remplacement.
- Absence de fiscalité et de frais de financement.
- Absence de prise en compte des aides financières.
- Absence d'actualisation des flux financiers.
- Absence de vérification de l'éligibilité au rachat.
- Absence d'application du plafond annuel de rachat.
- Absence de prise en compte de la durée du contrat de rachat.
- Coût de référence proportionnel à la puissance installée.

Les tarifs financiers utilisés sont ceux de la France,
même si un lieu situé dans un autre pays est sélectionné.

La production solaire dépend du lieu sélectionné,
mais les paramètres financiers représentent
un scénario résidentiel français.

Le temps de retour est un indicateur théorique.
Il ne constitue pas une garantie de rentabilité réelle,
notamment lorsqu'il dépasse la durée de vie de
l'installation ou la durée du contrat de rachat.

## Architecture des fonctionnalités 2 et 3

Les fichiers sont organisés selon leurs responsabilités.

| Dossier | Responsabilité |
|---|---|
| lib/models/ | Modèles de données et partage avec Provider |
| lib/services/ | Appels API et gestion du cache |
| lib/calculs/ | Constantes et fonctions de calcul pures |
| lib/ecrans/ | Interfaces utilisateur |
| test/ | Tests automatisés |

### Dépendances utilisées

- http : requêtes HTTP.
- shared_preferences : stockage local du cache.
- provider : partage des données entre les écrans.
- flutter_test : tests automatisés.

## Tests automatisés

Les fonctionnalités 2 et 3 disposent de 53 tests automatisés.

| Fichier | Nombre de tests |
|---|---:|
| calcul_solaire_test.dart | 6 |
| ensoleillement_test.dart | 5 |
| nasa_solaire_service_test.dart | 6 |
| cache_solaire_service_test.dart | 6 |
| production_solaire_modele_test.dart | 5 |
| tarif_electricite_test.dart | 5 |
| cre_service_test.dart | 8 |
| calcul_rentabilite_test.dart | 12 |
| **Total** | **53** |

Les réponses HTTP sont simulées avec MockClient afin
d'exécuter les tests sans requêtes réseau réelles.

Les tests vérifient notamment :

- Les calculs de production solaire.
- La conversion des réponses JSON.
- La gestion du cache.
- Le partage des résultats avec Provider.
- La récupération du tarif électrique.
- La gestion des erreurs HTTP.
- La sélection du tarif électrique.
- Les calculs de rentabilité financière.
- Les cas limites des calculs financiers.

### Commande d'exécution

```bash
flutter test test/calcul_solaire_test.dart test/ensoleillement_test.dart test/nasa_solaire_service_test.dart test/cache_solaire_service_test.dart test/production_solaire_modele_test.dart test/tarif_electricite_test.dart test/cre_service_test.dart test/calcul_rentabilite_test.dart
```

Résultat observé : 53 tests réussis.

## Tests manuels sur Android

L'application a été compilée et testée sur
un émulateur Android 13 (API 33).

Commande de compilation :

```bash
flutter build apk --debug
```

### Production solaire

Dix scénarios de vérification manuelle ont été validés,
notamment la récupération des données, les changements
de surface et de lieu, le cache et le fonctionnement
hors connexion avec des données déjà sauvegardées.

### Rentabilité financière

| Scénario | Résultat |
|---|---|
| Absence de production solaire | Validé |
| Partage des résultats avec Provider | Validé |
| Calcul avec les valeurs par défaut | Validé |
| Modification du devis | Validé |
| Autoconsommation à 100 % | Validé |
| Autoconsommation à 0 % | Validé |
| Coût négatif | Validé |
| Coût vide | Validé |
| Taux supérieur à 100 % | Validé |
| Taux négatif | Validé |
| Restauration du coût de référence | Validé |
| Erreur réseau et nouvelle tentative | Validé |
| Changement de lieu | Validé |
| Changement de surface | Validé |

Bilan : 14 scénarios de rentabilité validés.



## Gestion des favoris

### Objectif

L'application permet à l'utilisateur d'enregistrer plusieurs
lieux favoris afin de les retrouver rapidement.

Les favoris sont accessibles depuis le menu hamburger
(Drawer) de l'application.

### Fonctionnalités

L'utilisateur peut :

- Consulter le lieu actuellement sélectionné.
- Ajouter ce lieu aux favoris.
- Consulter la liste des lieux enregistrés.
- Supprimer un favori.
- Sélectionner un lieu favori.
- Retrouver ses favoris après fermeture de l'application.
- Gérer ses favoris sans connexion Internet.

### Persistance des données

Les favoris sont sauvegardés localement avec SharedPreferences.

Chaque lieu contient trois informations :

- Le nom.
- La latitude.
- La longitude.

Chaque objet Lieu est converti en chaîne JSON.

Les chaînes JSON sont enregistrées dans une liste
avec la méthode setStringList(), sous la clé favoris.

La méthode getStringList() permet de récupérer
les données sauvegardées.

Les données sont ensuite reconverties en objets Lieu.

### Architecture

| Fichier | Responsabilité |
|---|---|
| lib/models/lieu.dart | Représentation d'un lieu |
| lib/services/favoris_service.dart | Sauvegarde et récupération |
| lib/models/favoris_modele.dart | Gestion de la liste des favoris |
| lib/ecrans/favoris.dart | Interface graphique des favoris |
| lib/main.dart | Intégration de Provider et du Drawer |

### Gestion de l'état avec Provider

La classe FavorisModele utilise ChangeNotifier.

Elle permet de :

- Charger les favoris sauvegardés.
- Ajouter un favori.
- Supprimer un favori.
- Vérifier si un lieu est déjà enregistré.
- Gérer les états de chargement et les erreurs.

La méthode notifyListeners() permet d'actualiser
automatiquement l'interface graphique.

### Prévention des doublons

Deux lieux sont considérés comme identiques lorsque
leurs latitudes et leurs longitudes sont exactement égales.

Cette comparaison évite d'enregistrer plusieurs fois
le même lieu, même si son nom est différent.

Lorsque le lieu sélectionné est déjà enregistré,
le bouton d'ajout est désactivé.

### Protection des données

L'ajout et la suppression sont interdits tant que
le chargement initial des favoris n'a pas réussi.

Cette protection évite d'écraser les données existantes
en cas d'erreur de récupération.

Les modifications sont réalisées sur une copie de la liste.

La liste principale est actualisée après la réussite
de la sauvegarde.

En cas d'erreur de chargement, l'utilisateur peut réessayer.

Les données JSON invalides ne sont pas supprimées
ou réparées automatiquement.

### Partage du lieu sélectionné

Lorsqu'un utilisateur sélectionne un favori,
la méthode changerLieu() du modèle LieuActuel est appelée.

Le lieu sélectionné est ainsi partagé entre
les quatre fonctionnalités grâce à Provider.

L'utilisateur n'a pas besoin de saisir une nouvelle fois
le lieu enregistré.

### Fonctionnement hors connexion

La gestion des favoris ne nécessite aucune requête réseau.

L'ajout, la consultation, la suppression et la sélection
des favoris peuvent fonctionner sans connexion Internet.

Les fonctionnalités utilisant des API externes restent
soumises à leurs propres conditions de connexion et de cache.

### Tests automatisés des favoris

| Fichier | Nombre de tests |
|---|---:|
| favoris_service_test.dart | 8 |
| favoris_modele_test.dart | 16 |
| **Total** | **24** |

Les tests vérifient notamment :

- La sauvegarde et la récupération des favoris.
- La gestion de plusieurs lieux.
- La suppression des favoris.
- La prévention des doublons.
- Les notifications de ChangeNotifier.
- La gestion des erreurs de chargement.
- La protection contre l'écrasement des données.

Le stockage local est simulé avec
SharedPreferences.setMockInitialValues().

Commande d'exécution :

```bash
flutter test test/favoris_service_test.dart test/favoris_modele_test.dart
```

Résultat : 24 tests réussis.

### Tests manuels sur Android

| N° | Scénario | Résultat |
|---|---|---|
| 1 | Affichage du bouton hamburger | Validé |
| 2 | Ouverture du Drawer | Validé |
| 3 | Accès à l'écran des favoris | Validé |
| 4 | Affichage d'une liste initialement vide | Validé |
| 5 | Ajout d'Orléans | Validé |
| 6 | Prévention des doublons | Validé |
| 7 | Ajout de Paris | Validé |
| 8 | Sélection d'un favori | Validé |
| 9 | Partage du lieu entre les fonctionnalités | Validé |
| 10 | Suppression d'un favori | Validé |
| 11 | Persistance après fermeture de l'application | Validé |
| 12 | Fonctionnement sans Internet | Validé |
| 13 | Navigation entre les fonctionnalités | Validé |
| 14 | Vérification de l'interface graphique | Validé |

Bilan : 14 scénarios manuels validés.

## Bilan des fonctionnalités 2 et 3 et des favoris

### Tests automatisés

| Partie | Nombre de tests réussis |
|---|---:|
| Production solaire et cache | 23 |
| Modèle Provider solaire | 5 |
| Modèle tarifaire | 5 |
| Service API CRE | 8 |
| Calculs financiers | 12 |
| Service des favoris | 8 |
| Modèle Provider des favoris | 16 |
| **Total** | **77** |

Commande de vérification :

```bash
flutter test test/calcul_solaire_test.dart test/ensoleillement_test.dart test/nasa_solaire_service_test.dart test/cache_solaire_service_test.dart test/production_solaire_modele_test.dart test/tarif_electricite_test.dart test/cre_service_test.dart test/calcul_rentabilite_test.dart test/favoris_service_test.dart test/favoris_modele_test.dart
```

Résultat observé : 77 tests réussis.

### Tests manuels

| Fonctionnalité | Scénarios validés |
|---|---:|
| Production solaire | 10 |
| Rentabilité financière | 14 |
| Gestion des favoris | 14 |
| **Total** | **38** |

Les tests manuels ont été réalisés sur un émulateur
Android 13 (API 33).