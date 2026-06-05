import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

import '../models/firebase_route_models.dart';
import '../models/linea_trufi.dart';

class LineaService {
  final CollectionReference<Map<String, dynamic>> _rutasRef =
      FirebaseFirestore.instance.collection('rutas');
  final CollectionReference<Map<String, dynamic>> _paradasRef =
      FirebaseFirestore.instance.collection('paradas');

  Stream<List<LineaTrufi>> obtenerLineas() {
    return _rutasRef
        .where('activa', isEqualTo: true)
        .snapshots()
        .map(_lineasFromSnapshot);
  }

  Stream<List<LineaTrufi>> obtenerLineasPorTipo(String tipo) {
    return obtenerLineas().map(
      (lineas) => lineas.where((linea) => linea.tipo == tipo).toList(),
    );
  }

  Future<FirebaseRouteDetail?> obtenerDetalleRuta(String rutaId) async {
    if (rutaId.isEmpty) return null;

    final rutaDoc = await _rutasRef.doc(rutaId).get();
    if (!rutaDoc.exists) return null;

    final ruta = rutaDoc.data() ?? <String, dynamic>{};
    final paradasSnapshot =
        await _paradasRef.where('ruta_id', isEqualTo: rutaId).get();

    final paradas = paradasSnapshot.docs
        .map(FirebaseStopPoint.fromFirestore)
        .where(
          (parada) =>
              parada.point.latitude != 0 || parada.point.longitude != 0,
        )
        .toList()
      ..sort((a, b) => a.orden.compareTo(b.orden));

    return FirebaseRouteDetail(
      id: rutaDoc.id,
      nombre: ruta['nombre'] as String? ?? '',
      numeroLinea: ruta['numeroLinea'] as String? ?? '',
      color: ruta['color'] as String? ?? '#1565C0',
      shapePoints: _shapePointsFromMap(ruta),
      paradas: paradas,
    );
  }

  Future<void> agregarLinea(LineaTrufi linea) async {
    final data = linea.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();

    await _rutasRef.add(data);
  }

  Future<void> actualizarLinea(LineaTrufi linea) async {
    if (linea.id.isEmpty) {
      throw Exception('No se puede actualizar una línea sin ID.');
    }

    final data = linea.toMap();
    data['updatedAt'] = FieldValue.serverTimestamp();

    await _rutasRef.doc(linea.id).update(data);
  }

  Future<void> eliminarLinea(String id) async {
    if (id.isEmpty) {
      throw Exception('No se puede eliminar una línea sin ID.');
    }

    final batch = FirebaseFirestore.instance.batch();
    batch.delete(_rutasRef.doc(id));

    final paradas = await _paradasRef.where('ruta_id', isEqualTo: id).get();
    for (final parada in paradas.docs) {
      batch.delete(parada.reference);
    }

    await batch.commit();
  }

  Future<void> cambiarEstado({
    required String id,
    required bool activa,
  }) async {
    if (id.isEmpty) {
      throw Exception('No se puede cambiar el estado de una línea sin ID.');
    }

    await _rutasRef.doc(id).update({
      'activa': activa,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  List<LineaTrufi> _lineasFromSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final lineas = snapshot.docs.map((doc) {
      final data = doc.data();
      return LineaTrufi.fromMap(data, id: doc.id);
    }).toList();

    lineas.sort((a, b) => a.numeroLinea.compareTo(b.numeroLinea));
    return lineas;
  }

  List<LatLng> _shapePointsFromMap(Map<String, dynamic> data) {
    final rawPoints = data['shape_points'];
    if (rawPoints is! List) return const <LatLng>[];

    return rawPoints.map((point) {
      if (point is GeoPoint) {
        return LatLng(point.latitude, point.longitude);
      }
      if (point is Map) {
        final lat = (point['lat'] as num?)?.toDouble();
        final lon = (point['lon'] as num?)?.toDouble() ??
            (point['lng'] as num?)?.toDouble();
        if (lat != null && lon != null) return LatLng(lat, lon);
      }
      return null;
    }).whereType<LatLng>().toList();
  }
}
