const double rendementPanneau = 0.20;
const double ratioPerformance = 0.80;
const int joursParAn = 365;

// Calcul de l'ensoleillement annuel en kWh/m²/an
double calculerEnsoleillementAnnuel(double moyenneJournaliere) {
  return moyenneJournaliere * joursParAn;
}

// Calcul de la puissance crête en kWc
double calculerPuissanceCrete(double surface) {
  return surface * rendementPanneau;
}

// Calcul de la production annuelle en kWh/an
double calculerProductionAnnuelle(
  double moyenneJournaliere,
  double surface,
) {
  final ensoleillementAnnuel =
      calculerEnsoleillementAnnuel(moyenneJournaliere);

  final puissanceCrete = calculerPuissanceCrete(surface);

  return ensoleillementAnnuel *
      puissanceCrete *
      ratioPerformance;
}