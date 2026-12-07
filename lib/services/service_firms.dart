import 'dart:math';
import 'package:http/http.dart' as http;
import '../calculs/calcul_rectangle.dart';
import '../models/feu.dart';
import '../models/lieu.dart';
import 'lecture_firms.dart';

class ServiceFirms { // classe pour interroger l'API FIRMS et récupérer les feux de forêt
  final http.Client _client;
  ServiceFirms({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Feu>> feux(Lieu lieu, double rayonKm, DateTime debut,
      int nbJours, String cle) async {
    final rectangle = rectangleAutour(lieu.latitude, lieu.longitude, rayonKm);
    final tousLesFeux = <Feu>[];

    for (var i = 0; i < nbJours; i += 5) {
      final tranche = debut.add(Duration(days: i));
      final duree = min(5, nbJours - i);
      final date = tranche.toIso8601String().substring(0, 10);

      final reponse = await _client.get(Uri.parse(
          'https://firms.modaps.eosdis.nasa.gov/api/area/csv/$cle/MODIS_NRT/$rectangle/$duree/$date'));  
      if (reponse.statusCode != 200) {
        throw Exception('Erreur HTTP ${reponse.statusCode}');    
      }
      tousLesFeux.addAll(lireFeux(reponse.body));
            }
    return tousLesFeux;
  }
}