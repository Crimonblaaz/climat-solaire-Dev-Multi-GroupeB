class TarifElectricite {
  final int puissanceSouscrite;
  final double prixKwhTtc;
  final String dateDebut;
  final String? dateFin;

  TarifElectricite({
    required this.puissanceSouscrite,
    required this.prixKwhTtc,
    required this.dateDebut,
    required this.dateFin,
  });

  factory TarifElectricite.fromJson(Map<String, dynamic> json) {
    return TarifElectricite(
      puissanceSouscrite: json['P_SOUSCRITE'].toInt(),
      prixKwhTtc: json['PART_VARIABLE_TTC'].toDouble(),
      dateDebut: json['DATE_DEBUT'],
      dateFin: json['DATE_FIN'],
    );
  }
}
