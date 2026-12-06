class Feu {
  final double latitude;
  final double longitude;
  final String date; //AAAA-MM-JJ
  final double frp; // puissance en megawatts

  Feu({
    required this.latitude,
    required this.longitude,
    required this.date,
    required this.frp,
  });
}