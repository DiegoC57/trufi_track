import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/linea_trufi.dart';

class LineaService {
  final CollectionReference<Map<String, dynamic>> _lineasRef =
      FirebaseFirestore.instance.collection('lineas');

  /// Escucha todas las líneas en tiempo real.
  Stream<List<LineaTrufi>> obtenerLineas() {
    return _lineasRef
        .orderBy('numeroLinea')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return LineaTrufi.fromMap(
          doc.data(),
          id: doc.id,
        );
      }).toList();
    });
  }

  /// Escucha líneas por tipo: normal o especial.
  Stream<List<LineaTrufi>> obtenerLineasPorTipo(String tipo) {
    return _lineasRef
        .where('tipo', isEqualTo: tipo)
        .orderBy('numeroLinea')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return LineaTrufi.fromMap(
          doc.data(),
          id: doc.id,
        );
      }).toList();
    });
  }

  /// Agrega una nueva línea.
  Future<void> agregarLinea(LineaTrufi linea) async {
    await _lineasRef.add(linea.toMap());
  }

  /// Actualiza una línea existente.
  Future<void> actualizarLinea(LineaTrufi linea) async {
    if (linea.id.isEmpty) {
      throw Exception('No se puede actualizar una línea sin ID.');
    }

    await _lineasRef.doc(linea.id).update(linea.toMap());
  }

  /// Elimina una línea.
  Future<void> eliminarLinea(String id) async {
    if (id.isEmpty) {
      throw Exception('No se puede eliminar una línea sin ID.');
    }

    await _lineasRef.doc(id).delete();
  }

  /// Cambia el estado activo/inactivo.
  Future<void> cambiarEstado({
    required String id,
    required bool activa,
  }) async {
    if (id.isEmpty) {
      throw Exception('No se puede cambiar el estado de una línea sin ID.');
    }

    await _lineasRef.doc(id).update({
      'activa': activa,
    });
  }
}