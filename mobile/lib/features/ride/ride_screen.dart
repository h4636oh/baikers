import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../core/config/app_config.dart';
import '../../core/models/models.dart';
import '../../core/providers/providers.dart';
import '../../core/theme/app_theme.dart';

class RideScreen extends ConsumerStatefulWidget {
  const RideScreen({
    super.key,
    required this.sessionId,
    required this.role,
    this.joinCode,
  });

  final String sessionId;
  final String role;
  final String? joinCode;

  @override
  ConsumerState<RideScreen> createState() => _RideScreenState();
}

class _RideScreenState extends ConsumerState<RideScreen> {
  MapLibreMapController? _mapController;
  final AudioPlayer _alertPlayer = AudioPlayer();
  bool _initialized = false;

  static const _defaultAlerts = [
    ('fuel', 'Fuel Stop', Icons.local_gas_station, Colors.orange),
    ('emergency', 'Emergency', Icons.emergency, Colors.red),
    ('water', 'Water Break', Icons.water_drop, Colors.blue),
    ('restroom', 'Restroom', Icons.wc, Colors.purple),
    ('hazard', 'Police/Hazard', Icons.warning, Colors.amber),
    ('mechanical', 'Mechanical', Icons.build, Colors.grey),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initRide());
  }

  Future<void> _initRide() async {
    final user = ref.read(authStateProvider).value;
    final token = await ref.read(apiClientProvider).getToken();
    if (user == null || token == null) return;

    final controller = ref.read(rideControllerProvider);
    await controller.loadCachedRoute();

    final api = ref.read(apiClientProvider);
    // Build session model from known id
    final members = await api.getMembers(widget.sessionId);
    final session = SessionModel(
      id: widget.sessionId,
      joinCode: widget.joinCode ?? '------',
      leaderId: members.firstWhere((m) => m.role == 'leader', orElse: () => members.first).userId,
      status: 'active',
    );

    await controller.startRide(
      user: user,
      session: session,
      role: widget.role,
      token: token,
    );

    setState(() => _initialized = true);
  }

  @override
  void dispose() {
    ref.read(rideControllerProvider).endRide();
    _alertPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ride = ref.watch(rideControllerProvider);

    ref.listen(rideControllerProvider, (prev, next) {
      if (next.latestAlert != null && next.latestAlert != prev?.latestAlert) {
        _playAlertChime();
        _showAlertBanner(next.latestAlert!);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.role == 'leader' ? 'Leading Ride' : 'Following Ride'),
        actions: [
          if (widget.joinCode != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text('Code: ${widget.joinCode}', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.stop_circle),
            onPressed: () async {
              await ride.endRide(saveHistory: widget.role == 'leader');
              if (mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          MapLibreMap(
            styleString: AppConfig.mapStyleUrl,
            initialCameraPosition: CameraPosition(
              target: LatLng(
                ride.currentPosition?.latitude ?? 43.7384,
                ride.currentPosition?.longitude ?? 7.4246,
              ),
              zoom: 13,
            ),
            myLocationEnabled: true,
            onMapCreated: (c) => _mapController = c,
          ),
          if (ride.isOffline)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: MaterialBanner(
                content: Text('Offline — rerouting unavailable. Navigation continues locally.'),
                leading: Icon(Icons.cloud_off),
                backgroundColor: Colors.orange,
                actions: [SizedBox.shrink()],
              ),
            ),
          Positioned(
            top: ride.isOffline ? 56 : 8,
            left: 8,
            right: 8,
            child: _MemberListCard(members: ride.members.values.toList()),
          ),
          if (widget.role == 'leader')
            Positioned(
              right: 16,
              bottom: 120,
              child: FloatingActionButton.extended(
                onPressed: _showRouteDialog,
                icon: const Icon(Icons.route),
                label: const Text('Set Route'),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _AlertPanel(
              alerts: _defaultAlerts,
              onAlert: (type) => ride.sendAlert(type),
            ),
          ),
          if (!_initialized)
            const ColoredBox(
              color: Colors.black54,
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Future<void> _playAlertChime() async {
    try {
      await _alertPlayer.play(AssetSource('sounds/alert.mp3'));
    } catch (_) {
      await _alertPlayer.play(AssetSource('sounds/alert.wav'));
    }
  }

  void _showAlertBanner(AlertEvent alert) {
    final color = alert.alertType == 'emergency' ? Colors.red : Colors.orange;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: color,
        duration: const Duration(seconds: 5),
        content: Text('${alert.senderName}: ${_alertLabel(alert.alertType)}'),
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () => ref.read(rideControllerProvider).clearAlert(),
        ),
      ),
    );
  }

  String _alertLabel(String type) {
    return _defaultAlerts.firstWhere((a) => a.$1 == type, orElse: () => ('', type, Icons.info, Colors.grey)).$2;
  }

  Future<void> _showRouteDialog() async {
    final destLatController = TextEditingController(text: '43.7384');
    final destLngController = TextEditingController(text: '7.4246');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Destination'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: destLatController, decoration: const InputDecoration(labelText: 'Latitude')),
            TextField(controller: destLngController, decoration: const InputDecoration(labelText: 'Longitude')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Calculate')),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(rideControllerProvider).setRouteForLeader(
              destLat: double.parse(destLatController.text),
              destLng: double.parse(destLngController.text),
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Route calculated and synced')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Route failed: $e')));
        }
      }
    }
  }
}

class _MemberListCard extends StatelessWidget {
  const _MemberListCard({required this.members});

  final List<MemberModel> members;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black87,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Riders', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ...members.map((m) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      _StatusDot(status: m.connectionStatus),
                      const SizedBox(width: 8),
                      Expanded(child: Text('${m.displayName} (${m.role})')),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'online' => Colors.green,
      'gps_lost' => Colors.orange,
      _ => Colors.grey,
    };
    return Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
  }
}

class _AlertPanel extends StatelessWidget {
  const _AlertPanel({required this.alerts, required this.onAlert});

  final List<(String, String, IconData, Color)> alerts;
  final void Function(String type) onAlert;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1A1A1A),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: alerts.map((alert) {
            return SizedBox(
              width: AppTheme.minTouchTarget,
              height: AppTheme.minTouchTarget,
              child: IconButton(
                tooltip: alert.$2,
                style: IconButton.styleFrom(backgroundColor: alert.$4.withOpacity(0.3)),
                onPressed: () => onAlert(alert.$1),
                icon: Icon(alert.$3, color: alert.$4, size: 28),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
