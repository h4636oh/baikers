import 'package:maplibre_gl/maplibre_gl.dart';

import '../config/app_config.dart';
import '../models/models.dart';

/// Handles offline map region definition for route corridors (FR-3.1).
class OfflineMapService {
  OfflineMapService({this.controller});

  MapLibreMapController? controller;

  Future<void> cacheRouteRegion(RouteModel route, {double bufferKm = 2.0}) async {
    if (controller == null || route.maneuvers.isEmpty) return;

    final bbox = route.boundingBox;
    final bounds = LatLngBounds(
      southwest: LatLng(bbox['min_lat'] ?? 0, bbox['min_lng'] ?? 0),
      northeast: LatLng(bbox['max_lat'] ?? 0, bbox['max_lng'] ?? 0),
    );

    await controller!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, left: 40, top: 40, right: 40, bottom: 120),
    );
  }

  static String get styleUrl => AppConfig.mapStyleUrl;
}
