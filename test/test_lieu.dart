import '../lib/models/lieu.dart';

void main() { //test pour voir si la classe Lieu fonctionne correctement
  final orleans = Lieu(nom: 'Orleans', latitude: 47.9028, longitude: 1.9093);
  print(orleans.nom);
  print(orleans.latitude);
  print(orleans.longitude);
}