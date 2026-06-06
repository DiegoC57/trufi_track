import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

class FirebaseRouteDetail {
  final String id;
  final String nombre;
  final String numeroLinea;
  final String color;
  final List<LatLng> shapePoints;
  final List<FirebaseStopPoint> paradas;

  const FirebaseRouteDetail({
    required this.id,
    required this.nombre,
    required this.numeroLinea,
    required this.color,
    required this.shapePoints,
    required this.paradas,
  });

  List<LatLng> get stopPoints => paradas.map((parada) => parada.point).toList();
}

class FirebaseStopPoint {
  final String id;
  final String nombre;
  final LatLng point;
  final int orden;
  final String tipo;

  String get name => nombre;

  const FirebaseStopPoint({
    required this.id,
    required this.nombre,
    required this.point,
    required this.orden,
    required this.tipo,
  });

  factory FirebaseStopPoint.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final coordenadas = data['coordenadas'];
    final point = coordenadas is GeoPoint
        ? LatLng(coordenadas.latitude, coordenadas.longitude)
        : const LatLng(0, 0);

    return FirebaseStopPoint(
      id: doc.id,
      nombre: data['nombre'] as String? ?? '',
      point: point,
      orden: data['orden'] as int? ?? 0,
      tipo: data['tipo'] as String? ?? '',
    );
  }
}
