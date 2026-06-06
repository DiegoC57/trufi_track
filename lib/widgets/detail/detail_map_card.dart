import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/utils/color_utils.dart';
import '../../models/firebase_route_models.dart';
import '../../models/linea_trufi.dart';
import '../../services/linea_service.dart';
import '../../theme/app_theme.dart';

class DetailMapCard extends StatefulWidget {
  final LineaTrufi linea;
  final Color color;

  const DetailMapCard({super.key, required this.linea, required this.color});

  @override
  State<DetailMapCard> createState() => _DetailMapCardState();
}

class _DetailMapCardState extends State<DetailMapCard> {
  final MapController _mapController = MapController();
  LatLng? _userLocation;
  bool _locating = false;

  Future<void> _centerUser() async {
    setState(() => _locating = true);

    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) throw Exception('Activa el GPS del dispositivo.');

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Permiso de ubicación denegado.');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final point = LatLng(position.latitude, position.longitude);

      if (!mounted) return;
      setState(() => _userLocation = point);
      _mapController.move(point, 16);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FirebaseRouteDetail?>(
      future: LineaService().obtenerDetalleRuta(widget.linea.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _MapShell(
            child: Center(
              child: CircularProgressIndicator(color: widget.color),
            ),
          );
        }

        final detail = snapshot.data;

        if (detail == null ||
            (detail.shapePoints.isEmpty && detail.stopPoints.isEmpty)) {
          return _MapShell(
            child: _EmptyInteractiveMap(
              mapController: _mapController,
              userLocation: _userLocation,
              locating: _locating,
              onCenterUser: _centerUser,
              color: widget.color,
            ),
          );
        }

        return _MapShell(
          child: _InteractiveGtfsMap(
            mapController: _mapController,
            detail: detail,
            userLocation: _userLocation,
            locating: _locating,
            onCenterUser: _centerUser,
          ),
        );
      },
    );
  }
}

class _InteractiveGtfsMap extends StatelessWidget {
  final MapController mapController;
  final FirebaseRouteDetail detail;
  final LatLng? userLocation;
  final bool locating;
  final VoidCallback onCenterUser;

  const _InteractiveGtfsMap({
    required this.mapController,
    required this.detail,
    required this.userLocation,
    required this.locating,
    required this.onCenterUser,
  });

  @override
  Widget build(BuildContext context) {
    final points = detail.shapePoints.isNotEmpty
        ? detail.shapePoints
        : detail.stopPoints;
    final initialCenter = points.isNotEmpty
        ? points.first
        : const LatLng(-17.3895, -66.1568);
    final lineColor = ColorUtils.fromHex(
      detail.color.isEmpty ? '#1565C0' : detail.color,
    );

    return Stack(
      children: [
        FlutterMap(
          mapController: mapController,
          options: MapOptions(initialCenter: initialCenter, initialZoom: 14),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.trufitrack.trufi_track',
            ),
            if (detail.shapePoints.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: detail.shapePoints,
                    color: lineColor,
                    strokeWidth: 4,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                ...detail.paradas.map(
                  (stop) => Marker(
                    point: stop.point,
                    width: 34,
                    height: 34,
                    child: Tooltip(
                      message: stop.name,
                      child: Icon(
                        Icons.location_on_rounded,
                        color: lineColor,
                        size: 30,
                      ),
                    ),
                  ),
                ),
                if (userLocation != null)
                  Marker(
                    point: userLocation!,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.my_location_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          right: 12,
          bottom: 12,
          child: FloatingActionButton.small(
            heroTag: 'detail_map_location_${detail.id}',
            onPressed: locating ? null : onCenterUser,
            backgroundColor: AppColors.primary,
            child: locating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.my_location_rounded),
          ),
        ),
      ],
    );
  }
}

class _EmptyInteractiveMap extends StatelessWidget {
  final MapController mapController;
  final LatLng? userLocation;
  final bool locating;
  final VoidCallback onCenterUser;
  final Color color;

  const _EmptyInteractiveMap({
    required this.mapController,
    required this.userLocation,
    required this.locating,
    required this.onCenterUser,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    const cochabambaCenter = LatLng(
      -17.3895,
      -66.1568,
    );

    return Stack(
      children: [
        FlutterMap(
          mapController: mapController,
          options: const MapOptions(
            initialCenter: cochabambaCenter,
            initialZoom: 12,
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName:
                  'com.trufitrack.trufi_track',
            ),
            if (userLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: userLocation!,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.my_location_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),

        Positioned(
          top: 12,
          left: 12,
          right: 12,
          child: Card(
            color: Colors.white.withValues(alpha: 0.95),
            child: const Padding(
              padding: EdgeInsets.all(10),
              child: Text(
                'Ruta geográfica no disponible.\nEsta línea fue registrada manualmente.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),

        Positioned(
          right: 12,
          bottom: 12,
          child: FloatingActionButton.small(
            heroTag: 'empty_map_location',
            onPressed: locating ? null : onCenterUser,
            backgroundColor: AppColors.primary,
            child: locating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.my_location_rounded),
          ),
        ),
      ],
    );
  }
}

class _MapShell extends StatelessWidget {
  final Widget child;

  const _MapShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 340, minHeight: 260),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(18), child: child),
    );
  }
}

