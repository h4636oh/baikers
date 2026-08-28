import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../config/app_config.dart';
import '../database/app_database.dart';
import '../models/models.dart';
import 'api_client.dart';
import 'offline_map_service.dart';
import 'websocket_service.dart';

class LocationPing {
  const LocationPing({
    required this.lat,
    required this.lng,
    required this.heading,
    required this.ts,
  });

  final double lat;
  final double lng;
  final double heading;
  final int ts;

  Map<String, dynamic> toJson() => {
        'lat': lat,
        'lng': lng,
        'heading': heading,
        'ts': ts,
      };
}

class RideController extends ChangeNotifier {
  RideController({
    required this.api,
    required this.ws,
    required this.db,
  });

  final ApiClient api;
  final WebSocketService ws;
  final AppDatabase db;

  final FlutterTts _tts = FlutterTts();
  final OfflineMapService _offlineMap = OfflineMapService();
  StreamSubscription<Position>? _positionSub;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _gpsLostTimer;

  UserModel? user;
  SessionModel? session;
  String role = 'follower';
  RouteModel? route;
  final Map<String, MemberModel> members = {};
  AlertEvent? latestAlert;
  bool isOffline = false;
  bool isNavigating = false;
  int _nextManeuverIndex = 0;
  final Set<int> _announcedManeuvers = {};

  Position? currentPosition;

  Future<void> initTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.9);
  }

  Future<void> startRide({
    required UserModel user,
    required SessionModel session,
    required String role,
    required String token,
  }) async {
    this.user = user;
    this.session = session;
    this.role = role;
    isNavigating = true;
    await WakelockPlus.enable();
    await initTts();

    members.clear();
    final initialMembers = await api.getMembers(session.id);
    for (final m in initialMembers) {
      members[m.userId] = m;
    }

    await ws.connect(
      sessionId: session.id,
      token: token,
      onMessage: _handleWsMessage,
    );

    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final offline = results.every((r) => r == ConnectivityResult.none);
      _setOffline(offline);
    });

    await _startLocationStream();
    notifyListeners();
  }

  Future<void> _startLocationStream() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }

    var intervalMs = AppConfig.locationIntervalUrbanMs;
    _positionSub?.cancel();
    _positionSub = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
        timeLimit: Duration(milliseconds: intervalMs),
      ),
    ).listen((position) async {
      currentPosition = position;
      if (position.speed >= AppConfig.highwaySpeedThresholdMps) {
        intervalMs = AppConfig.locationIntervalHighwayMs;
      } else {
        intervalMs = AppConfig.locationIntervalUrbanMs;
      }

      final ping = LocationPing(
        lat: position.latitude,
        lng: position.longitude,
        heading: position.heading,
        ts: DateTime.now().millisecondsSinceEpoch,
      );

      if (user != null) {
        members[user!.id] = (members[user!.id] ??
                MemberModel(
                  userId: user!.id,
                  displayName: user!.displayName,
                  role: role,
                  connectionStatus: 'online',
                ))
            .copyWith(
          lat: ping.lat,
          lng: ping.lng,
          heading: ping.heading,
          connectionStatus: 'online',
        );
      }

      _resetGpsLostTimer();

      if (isOffline || !ws.isConnected) {
        await db.enqueueLocation(
          sessionId: session!.id,
          lat: ping.lat,
          lng: ping.lng,
          heading: ping.heading,
          ts: ping.ts,
        );
      } else {
        ws.sendLocation(
          lat: ping.lat,
          lng: ping.lng,
          heading: ping.heading,
          ts: ping.ts,
        );
      }

      _checkManeuverAnnouncements(position);
      notifyListeners();
    });
  }

  void _resetGpsLostTimer() {
    _gpsLostTimer?.cancel();
    _gpsLostTimer = Timer(const Duration(seconds: 15), () {
      if (user != null) {
        ws.sendPresence('gps_lost');
        members[user!.id] = members[user!.id]!.copyWith(connectionStatus: 'gps_lost');
        notifyListeners();
      }
    });
  }

  Future<void> _setOffline(bool offline) async {
    if (offline == isOffline) return;
    isOffline = offline;
    if (!offline && ws.isConnected && session != null) {
      final queued = await db.drainQueue(session!.id);
      if (queued.isNotEmpty) {
        ws.sendLocationBurst(queued
            .map((r) => {
                  'lat': r.lat,
                  'lng': r.lng,
                  'heading': r.heading,
                  'ts': r.ts,
                })
            .toList());
      }
    }
    notifyListeners();
  }

  void _handleWsMessage(Map<String, dynamic> message) {
    final type = message['type'] as String?;
    switch (type) {
      case 'location':
        final userId = message['user_id'] as String;
        members[userId] = (members[userId] ??
                MemberModel(
                  userId: userId,
                  displayName: 'Rider',
                  role: 'follower',
                  connectionStatus: 'online',
                ))
            .copyWith(
          lat: (message['lat'] as num).toDouble(),
          lng: (message['lng'] as num).toDouble(),
          heading: (message['heading'] as num?)?.toDouble(),
          connectionStatus: 'online',
        );
        break;
      case 'presence':
        final userId = message['user_id'] as String;
        final status = message['status'] as String;
        if (members.containsKey(userId)) {
          members[userId] = members[userId]!.copyWith(connectionStatus: status);
        }
        break;
      case 'member_joined':
        final u = message['user'] as Map<String, dynamic>;
        members[u['user_id'] as String] = MemberModel(
          userId: u['user_id'] as String,
          displayName: u['display_name'] as String,
          role: u['role'] as String,
          connectionStatus: 'online',
          avatarUrl: u['avatar_url'] as String?,
        );
        break;
      case 'route_updated':
        route = RouteModel.fromJson(message['route'] as Map<String, dynamic>);
        _nextManeuverIndex = 0;
        _announcedManeuvers.clear();
        _cacheRouteLocally();
        isNavigating = true;
        break;
      case 'alert':
        latestAlert = AlertEvent.fromJson(message);
        break;
      case 'snapshot':
        final locations = message['locations'] as Map<String, dynamic>? ?? {};
        final presence = message['presence'] as Map<String, dynamic>? ?? {};
        for (final entry in locations.entries) {
          final loc = entry.value as Map<String, dynamic>;
          members[entry.key] = (members[entry.key] ??
                  MemberModel(
                    userId: entry.key,
                    displayName: 'Rider',
                    role: 'follower',
                    connectionStatus: presence[entry.key] as String? ?? 'online',
                  ))
              .copyWith(
            lat: (loc['lat'] as num).toDouble(),
            lng: (loc['lng'] as num).toDouble(),
            heading: (loc['heading'] as num?)?.toDouble(),
            connectionStatus: presence[entry.key] as String? ?? 'online',
          );
        }
        break;
    }
    notifyListeners();
  }

  Future<void> _cacheRouteLocally() async {
    if (route == null || session == null) return;
    await db.cacheRoute(
      sessionId: session!.id,
      polyline: route!.polyline,
      maneuversJson: jsonEncode(route!.maneuvers.map((m) => m.toJson()).toList()),
      boundingBoxJson: jsonEncode(route!.boundingBox),
    );
    await _offlineMap.cacheRouteRegion(route!);
  }

  Future<void> loadCachedRoute() async {
    if (session == null) return;
    final cached = await db.getRoute(session!.id);
    if (cached == null) return;
    final maneuvers = (jsonDecode(cached.maneuversJson) as List<dynamic>)
        .map((e) => ManeuverModel.fromJson(e as Map<String, dynamic>))
        .toList();
    route = RouteModel(
      polyline: cached.polyline,
      maneuvers: maneuvers,
      boundingBox: (jsonDecode(cached.boundingBoxJson) as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
    );
    notifyListeners();
  }

  Future<RouteModel> setRouteForLeader({
    required double destLat,
    required double destLng,
    List<Map<String, double>> waypoints = const [],
  }) async {
    final result = await api.setRoute(
      sessionId: session!.id,
      destLat: destLat,
      destLng: destLng,
      waypoints: waypoints,
    );
    route = result;
    await _cacheRouteLocally();
    notifyListeners();
    return result;
  }

  void sendAlert(String alertType) {
    ws.sendAlert(alertType: alertType, senderName: user?.displayName ?? 'Rider');
  }

  void clearAlert() {
    latestAlert = null;
    notifyListeners();
  }

  void _checkManeuverAnnouncements(Position position) {
    if (route == null || route!.maneuvers.isEmpty) return;

    while (_nextManeuverIndex < route!.maneuvers.length) {
      final maneuver = route!.maneuvers[_nextManeuverIndex];
      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        maneuver.lat,
        maneuver.lng,
      );

      final idx = _nextManeuverIndex;
      if (distance < AppConfig.maneuverAnnounceNearM && !_announcedManeuvers.contains(idx * 10 + 1)) {
        _announcedManeuvers.add(idx * 10 + 1);
        _tts.speak(maneuver.instruction);
        _nextManeuverIndex++;
      } else if (distance < AppConfig.maneuverAnnounceFarM && !_announcedManeuvers.contains(idx * 10)) {
        _announcedManeuvers.add(idx * 10);
        _tts.speak('In ${distance.round()} meters, ${maneuver.instruction}');
        break;
      } else {
        break;
      }
    }
  }

  double? distanceToRouteMeters() {
    if (route == null || currentPosition == null || route!.maneuvers.isEmpty) {
      return null;
    }
    var minDist = double.infinity;
    for (final m in route!.maneuvers) {
      final d = Geolocator.distanceBetween(
        currentPosition!.latitude,
        currentPosition!.longitude,
        m.lat,
        m.lng,
      );
      minDist = min(minDist, d);
    }
    return minDist;
  }

  Future<void> endRide({bool saveHistory = false}) async {
    if (saveHistory && session != null && role == 'leader') {
      await api.saveRouteHistory(session!.id);
    }
    await _positionSub?.cancel();
    await _connectivitySub?.cancel();
    _gpsLostTimer?.cancel();
    await ws.disconnect();
    await WakelockPlus.disable();
    isNavigating = false;
    notifyListeners();
  }

  @override
  void dispose() {
    endRide();
    super.dispose();
  }
}
