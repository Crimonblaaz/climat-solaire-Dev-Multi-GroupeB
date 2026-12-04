import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/tarif_electricite.dart';

class CreService {
  final http.Client _client;

  CreService({http.Client? client}) : _client = client ?? http.Client();

  Future<TarifElectricite> recupererTarif() async {
    const url =
        'https://tabular-api.data.gouv.fr/api/resources/'
        'c13d05e5-9e55-4d03-bf7e-042a2ade7e49/data/'
        '?P_SOUSCRITE__exact=6&page_size=100';

    final response = await _client.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);

      final List<dynamic> donnees = jsonData['data'];

      final List<TarifElectricite> tarifsValides = [];

      for (final element in donnees) {
        final tarif = TarifElectricite.fromJson(element);

        if (tarif.puissanceSouscrite == 6 &&
            tarif.dateFin == null &&
            tarif.prixKwhTtc.isFinite &&
            tarif.prixKwhTtc > 0) {
          tarifsValides.add(tarif);
        }
      }

      if (tarifsValides.isEmpty) {
        throw Exception('Aucun tarif électrique valide trouvé.');
      }

      if (tarifsValides.length > 1) {
        throw Exception('Plusieurs tarifs électriques possibles.');
      }

      return tarifsValides.first;
    } else {
      throw Exception(
        'Impossible de récupérer le tarif électrique : '
        '${response.statusCode}',
      );
    }
  }

  void fermer() {
    _client.close();
  }
}
