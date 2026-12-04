class Ensoleillement {
  final Map<String, double> valeursMensuelles;
  final double moyenneAnnuelle;

  Ensoleillement({
    required this.valeursMensuelles,
    required this.moyenneAnnuelle,
  });

  factory Ensoleillement.fromJson(Map<String, dynamic> json) {
    final donnees =
        json['properties']['parameter']['ALLSKY_SFC_SW_DWN'];

    final Map<String, double> mois = {
      'JAN': donnees['JAN'].toDouble(),
      'FEB': donnees['FEB'].toDouble(),
      'MAR': donnees['MAR'].toDouble(),
      'APR': donnees['APR'].toDouble(),
      'MAY': donnees['MAY'].toDouble(),
      'JUN': donnees['JUN'].toDouble(),
      'JUL': donnees['JUL'].toDouble(),
      'AUG': donnees['AUG'].toDouble(),
      'SEP': donnees['SEP'].toDouble(),
      'OCT': donnees['OCT'].toDouble(),
      'NOV': donnees['NOV'].toDouble(),
      'DEC': donnees['DEC'].toDouble(),
    };

    return Ensoleillement(
      valeursMensuelles: mois,
      moyenneAnnuelle: donnees['ANN'].toDouble(),
    );
  }
}