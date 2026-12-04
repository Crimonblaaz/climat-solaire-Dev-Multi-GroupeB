import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ensoleillement.dart';
import '../models/lieu.dart';

class NasaSolaireService {
  Future<Ensoleillement> recupererEnsoleillement(Lieu lieu) async {
    final url =
        'https://power.larc.nasa.gov/api/temporal/climatology/point'
        '?parameters=ALLSKY_SFC_SW_DWN'
        '&community=RE'
        '&longitude=${lieu.longitude}'
        '&latitude=${lieu.latitude}'
        '&format=JSON';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData =
          json.decode(response.body);

      return Ensoleillement.fromJson(jsonData);
    } else {
      throw Exception(
        'Impossible de récupérer les données solaires : '
        '${response.statusCode}',
      );
    }
  }
}