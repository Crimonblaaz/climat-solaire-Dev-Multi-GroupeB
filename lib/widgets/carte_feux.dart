import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/feu.dart';
import '../models/lieu.dart';

class CarteFeux extends StatelessWidget {
  final Lieu lieu;
  final List<Feu> feux;

  const CarteFeux({super.key, required this.lieu, required this.feux});

  @override
  Widget build(BuildContext context) {
    // Un marqueur par feu
    final marqueurs = <Marker>[];
    for (final feu in feux) {
      marqueurs.add(
        Marker(
          point: LatLng(feu.latitude, feu.longitude),
          width: 24,
          height: 24,
          child: const Icon(Icons.local_fire_department,
              color: Colors.red, size: 24),
        ),
      );
    }

    return FlutterMap(
      key: ValueKey('${lieu.latitude},${lieu.longitude}'),
      options: MapOptions(
        initialCenter: LatLng(lieu.latitude, lieu.longitude),
        initialZoom: 8,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.climat_solaire',
        ),
        MarkerLayer(markers: marqueurs),],
    );
  }
}