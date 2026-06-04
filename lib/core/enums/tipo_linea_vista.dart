enum TipoLineaVista {
  normal,
  especial,
}

extension TipoLineaVistaExtension on TipoLineaVista {
  String get tipoFirestore {
    switch (this) {
      case TipoLineaVista.normal:
        return 'normal';
      case TipoLineaVista.especial:
        return 'especial';
    }
  }

  String get titulo {
    switch (this) {
      case TipoLineaVista.normal:
        return 'Líneas de Trufis';
      case TipoLineaVista.especial:
        return 'Líneas Especiales';
    }
  }

  String get textoContador {
    switch (this) {
      case TipoLineaVista.normal:
        return 'líneas disponibles';
      case TipoLineaVista.especial:
        return 'líneas especiales disponibles';
    }
  }

  bool get esNormal => this == TipoLineaVista.normal;
}