import '../lib/models/lieu.dart';
import '../lib/services/service_nasa_power.dart';

void main() async {
  final orleans = Lieu(nom: 'Orleans', latitude: 47.9028, longitude: 1.9093);
  final liste = await ServiceNasaPower().temperaturesAnnuelles(orleans);
  for (final t in liste) {
    print('${t.annee} : ${t.temperature}');
  }
}