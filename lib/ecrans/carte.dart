import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/lieu.dart';
import '../models/lieu_actuel.dart';

class EcranCarte extends StatelessWidget {
  const EcranCarte({super.key});

  @override
  Widget build(BuildContext context) {
    final lieu = Provider.of<LieuActuel>(context, listen: false).lieu;

    return Scaffold(
      appBar: AppBar(title: const Text('Choisir un lieu sur la carte')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('Appuyez longuement sur la carte pour choisir un lieu.'),
          ),
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: LatLng(lieu.latitude, lieu.longitude),
                initialZoom: 6,
                onLongPress: (position, point) {
                  Lieu lieu = Lieu(
                    nom: 'Point (${point.latitude.toStringAsFixed(2)}, ${point.longitude.toStringAsFixed(2)})', // nom du lieu basé sur les coordonnées
                    latitude: point.latitude,
                    longitude: point.longitude,
                  );
                  Provider.of<LieuActuel>(context, listen: false).changerLieu(lieu);
                  Navigator.pop(context); 
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.climat_solaire',
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(4),
            child: Text('Carte : © OpenStreetMap'),
          ),
        ],
      ),
    );
  }
}