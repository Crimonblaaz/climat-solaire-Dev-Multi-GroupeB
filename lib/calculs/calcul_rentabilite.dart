import 'constantes_rentabilite.dart';

// Calcul du cout estime de l'installation en euros.
double calculerCoutInstallation(double puissanceCrete) {
  return puissanceCrete * coutInstallationParKwc;
}

// Calcul de l'energie autoconsommee en kWh/an.
double calculerEnergieAutoconsommee(
  double productionAnnuelle,
  double tauxAutoconsommation,
) {
  return productionAnnuelle * tauxAutoconsommation;
}

// Calcul de l'energie revendue en kWh/an.
double calculerEnergieRevendue(
  double productionAnnuelle,
  double tauxAutoconsommation,
) {
  return productionAnnuelle -
      calculerEnergieAutoconsommee(productionAnnuelle, tauxAutoconsommation);
}

// Calcul des economies annuelles en euros.
double calculerEconomiesAnnuelles(double energieAutoconsommee, double prixKwh) {
  return energieAutoconsommee * prixKwh;
}

// Calcul des revenus annuels de la revente en euros.
double calculerRevenusAnnuels(double energieRevendue, double tarifRachat) {
  return energieRevendue * tarifRachat;
}

// Calcul du gain annuel total en euros.
double calculerGainAnnuel(double economies, double revenus) {
  return economies + revenus;
}

// Calcul du temps de retour sur investissement en annees.
double? calculerTempsRetour(double coutInstallation, double gainAnnuel) {
  if (gainAnnuel <= 0) {
    return null;
  }

  return coutInstallation / gainAnnuel;
}
