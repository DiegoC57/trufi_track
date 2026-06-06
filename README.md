# TrufiTrack

**TrufiTrack** es una aplicación móvil desarrollada con Flutter para la visualización y consulta de rutas de trufis en la ciudad de Cochabamba, Bolivia.

## Descripción
Este proyecto permite a los usuarios buscar líneas de transporte público, ver sus recorridos detallados, paradas, horarios y mapas de ruta. Está diseñado para mejorar la experiencia de movilidad urbana en Cochabamba.

## Características
- **Pantalla de Inicio:** Listado dinámico de todas las líneas disponibles.
- **Buscador en Tiempo Real:** Filtra líneas por número, nombre, recorrido o paradas.
- **Detalle de Línea:** Información completa que incluye:
  - Recorrido textual detallado.
  - Puntos de salida y llegada.
  - Horarios de circulación.
  - Mapa estático de la ruta.
- **Splash Screen:** Pantalla de bienvenida con animaciones de marca.

## Tecnologías
- **Framework:** Flutter 3.41.7
- **Lenguaje:** Dart 3.11.5
- **Arquitectura:** Basada en modelos de datos (MVC simple para prototipado).
- **Datos:** Firebase (Cloud Firestore + Firebase Auth) y datos GTFS locales.

---

## Configuración del entorno de desarrollo

### 1. Requisitos previos
- **Flutter SDK** `>=3.38.4` (probado con 3.41.7)
- **Dart SDK** `^3.11.5` (incluido con Flutter)
- **Android Studio** o **Visual Studio Code** con las extensiones de Flutter y Dart
- **JDK 17** (necesario para la compilación Android Gradle)
- **Android SDK** con `cmdline-tools`, `platform-tools` y al menos una plataforma Android instalada
- **Git** para clonar el repositorio

Verificar la instalación:
```bash
flutter --version
flutter doctor
```

> Si `flutter doctor` reporta problemas con Android licenses, ejecutar:
> ```bash
> flutter doctor --android-licenses
> ```

### 2. Clonar el repositorio
```bash
git clone https://github.com/TU_USUARIO/trufi_track.git
cd trufi_track
```

### 3. Instalar dependencias
```bash
flutter pub get
```

Este comando descarga todas las librerías declaradas en `pubspec.yaml` y fija sus versiones según `pubspec.lock`.

### 4. Configurar Firebase (obligatorio)

El proyecto usa Firebase (Cloud Firestore y Auth). El archivo de configuración **no se incluye en el repositorio** por seguridad; cada desarrollador debe generarlo.

#### a) Crear el proyecto en Firebase
1. Ir a [Firebase Console](https://console.firebase.google.com/).
2. Crear un nuevo proyecto (por ejemplo `TrufiTrack`).
3. Registrar una app Android con el package name: `com.trufitrack.trufi_track`.

#### b) Descargar `google-services.json`
1. En la consola del proyecto Firebase, ir a **Configuración del proyecto → Tus apps → Android**.
2. Descargar `google-services.json`.
3. Colocarlo en la ruta:
   ```
   android/app/google-services.json
   ```
   (Ya existe uno de ejemplo en el repo, reemplazarlo por el propio).

#### c) Habilitar servicios
- **Authentication → Sign-in method:** habilitar el proveedor deseado (Email/Contraseña, Google, etc.).
- **Firestore Database:** crear la base en modo producción o prueba y poblar con los datos GTFS (ver script en `scripts/`).

#### d) Subir datos GTFS a Firestore (opcional, para datos reales)
Hay un script de seed en la raíz del proyecto:
```bash
dart scripts/upload_cleaned_gtfs_to_firebase.dart
```
Más detalles en [`scripts/README_GTFS_FIREBASE.md`](scripts/README_GTFS_FIREBASE.md).

### 5. Verificar assets
Asegurarse de que existan los siguientes directorios con contenido:
```
assets/
  images/    # Imágenes estáticas (logo, íconos)
  gtfs/data/ # Archivos GTFS (CSV: routes.txt, stops.txt, trips.txt, etc.)
```
Ambos directorios ya están declarados en `pubspec.yaml` bajo la clave `flutter.assets`.

### 6. Ejecutar la aplicación

Conectar un dispositivo físico (con depuración USB activada) o iniciar un emulador, verificar con:
```bash
flutter devices
```

#### Modo debug (desarrollo)
```bash
flutter run
```

#### Compilar para Android
```bash
# APK de instalación directa
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk

# Android App Bundle (para Google Play)
flutter build appbundle --release
# → build/app/outputs/bundle/release/app-release.aab
```

> **Nota sobre la firma:** el `build.gradle.kts` está configurado para firmar los builds `release` con la **clave de debug** (`signingConfigs.getByName("debug")`). Esto sirve para probar la app localmente, pero **no es válido para publicar en Google Play**. Para producción se debe:
> 1. Generar un keystore propio:
>    ```bash
>    keytool -genkey -v -keystore ~/trufitrack-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias trufitrack
>    ```
> 2. Crear `android/key.properties` con las credenciales.
> 3. Actualizar `android/app/build.gradle.kts` para leer ese keystore.

### 7. Análisis y formato de código
```bash
# Linter
flutter analyze

# Formatear código Dart
dart format .
```

Las reglas de linting están definidas en `analysis_options.yaml` (heredan de `flutter_lints`).

---

## Estructura del proyecto
```
trufitrack_work/
├── android/                       # Proyecto nativo Android (Gradle KTS)
│   ├── app/
│   │   ├── build.gradle.kts       # Configuración de la app Android
│   │   └── google-services.json   # Configuración Firebase (no versionar en prod)
│   ├── build.gradle.kts
│   └── settings.gradle.kts
├── assets/
│   ├── images/                    # Recursos gráficos
│   └── gtfs/data/                 # Archivos GTFS (CSV de rutas y paradas)
├── lib/                           # Código fuente Dart/Flutter
├── scripts/
│   ├── upload_cleaned_gtfs_to_firebase.dart  # Seed de Firestore
│   └── README_GTFS_FIREBASE.md
├── test/                          # Tests unitarios y de widgets
├── web/                           # Build web (opcional)
├── windows/                       # Build de escritorio Windows (opcional)
├── analysis_options.yaml          # Reglas de linting
├── pubspec.yaml                   # Dependencias y configuración principal
├── pubspec.lock                   # Versiones exactas resueltas
└── README.md
```

## Solución de problemas comunes

| Problema | Solución |
|----------|----------|
| `flutter pub get` falla por dependencias | Ejecutar `flutter clean && flutter pub get` |
| `Gradle daemon compilation failed` | Eliminar `build/` y `android/.gradle/`, luego reintentar |
| `MissingPluginException` en runtime | Ejecutar `flutter clean`, `flutter pub get` y reiniciar la app |
| Firebase no inicializa | Verificar que `google-services.json` esté en `android/app/` y que el `applicationId` coincida |
| Mapa no carga tiles | Comprobar conexión a internet y permisos de internet en `AndroidManifest.xml` |
| Geolocalización no funciona | Verificar permisos de ubicación concedidos en el dispositivo |

---

## Licencia
Proyecto académico — Universidad Mayor de San Simón (UMSS).
