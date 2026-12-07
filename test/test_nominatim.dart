import 'dart:convert';
import 'package:http/http.dart' as http;
import '../lib/services/service_nominatim.dart';

void main() async { //test de la classe ServiceNominatim pour voir si elle renvoie bien les lieux correspondant à une recherche
  final serviceNominatim = ServiceNominatim();
  final lieux = await serviceNominatim.chercherLieux('Orleans');
  for (final lieu in lieux) {
    print('Nom: ${lieu.nom}, Latitude: ${lieu.latitude}, Longitude: ${lieu.longitude}');
  }
}