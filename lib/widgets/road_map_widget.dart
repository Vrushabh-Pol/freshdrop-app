import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../core/theme.dart';
import '../services/route_service.dart';

/// Displays an EXACT turn-by-turn road route (OpenStreetMap + OSRM).
/// NEVER draws a straight line between driver and customer!
/// Shared across Customer App, Delivery Boy App, and Admin Web Panel.
class ExactRoadMap extends StatefulWidget {
  final LatLng from;
  final LatLng to;
  final String fromLabel;
  final String toLabel;
  final bool isTanker;
  final double height;
  final bool allowSimulate;
  final ValueChanged<LatLng>? onDriverMoved;

  const ExactRoadMap({
    super.key,
    required this.from,
    required this.to,
    this.fromLabel = 'Driver',
    this.toLabel = 'Customer Drop Pin',
    this.isTanker = false,
    this.height = 290,
    this.allowSimulate = true,
    this.onDriverMoved,
  });

  @override
  State<ExactRoadMap> createState() => _ExactRoadMapState();
}

class _ExactRoadMapState extends State<ExactRoadMap> {
  final MapController _mapCtrl = MapController();
  ExactRoadRoute? _route;
  bool _loading = true;
  bool _showSteps = false;
  Timer? _simTimer;
  int _simIdx = 0;
  late LatLng _currentDriver;

  @override
  void initState() {
    super.initState();
    _currentDriver = widget.from;
    _loadRoute();
  }

  @override
  void didUpdateWidget(covariant ExactRoadMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.from != widget.from || oldWidget.to != widget.to) {
      _currentDriver = widget.from;
      _loadRoute();
    }
  }

  Future<void> _loadRoute() async {
    setState(() => _loading = true);
    final r = await RouteService.fetchRoadRoute(
      from: _currentDriver,
      to: widget.to,
    );
    if (!mounted) return;
    setState(() {
      _route = r;
      _loading = false;
      _simIdx = 0;
    });
    if (r != null && r.points.length > 1) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (!mounted) return;
        try {
          _mapCtrl.fitCamera(
            CameraFit.bounds(
              bounds: LatLngBounds.fromPoints(r.points),
              padding: const EdgeInsets.all(42),
            ),
          );
        } catch (_) {}
      });
    }
  }

  void _toggleSimulate() {
    if (_simTimer != null) {
      _simTimer?.cancel();
      setState(() => _simTimer = null);
      return;
    }
    final pts = _route?.points;
    if (pts == null || pts.length < 2) return;
    _simTimer = Timer.periodic(const Duration(milliseconds: 450), (_) {
      if (!mounted) return;
      if (_simIdx >= pts.length - 1) {
        _simTimer?.cancel();
        setState(() => _simTimer = null);
        return;
      }
      _simIdx += (pts.length / 40).ceil().clamp(1, 8);
      if (_simIdx >= pts.length) _simIdx = pts.length - 1;
      setState(() {
        _currentDriver = pts[_simIdx];
      });
      widget.onDriverMoved?.call(_currentDriver);
    });
    setState(() {});
  }

  @override
  void dispose() {
    _simTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pts = _route?.points ?? [];
    final remaining = pts.isNotEmpty && _simIdx < pts.length
        ? pts.sublist(_simIdx)
        : pts;
    final traveled = pts.isNotEmpty && _simIdx > 0
        ? pts.sublist(0, (_simIdx + 1).clamp(1, pts.length))
        : <LatLng>[];

    final progress = pts.length > 1 ? _simIdx / (pts.length - 1) : 0.0;
    final remKm = (_route?.distanceKm ?? 0) * (1 - progress);
    final remMin = ((_route?.durationMin ?? 0) * (1 - progress)).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: widget.height,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapCtrl,
                  options: MapOptions(
                    initialCenter: _currentDriver,
                    initialZoom: 13.5,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.freshdrop.app',
                    ),
                    // Exact traveled road path (green subtle trail)
                    if (traveled.length > 1)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: traveled,
                            strokeWidth: 5,
                            color: FDColors.green.withValues(alpha: 0.75),
                          ),
                        ],
                      ),
                    // Exact remaining road path (dual-layer blue route — NEVER straight line!)
                    if (remaining.length > 1)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: remaining,
                            strokeWidth: 8,
                            color: FDColors.navy.withValues(alpha: 0.25),
                          ),
                          Polyline(
                            points: remaining,
                            strokeWidth: 4.5,
                            color: widget.isTanker ? FDColors.amber : FDColors.blue,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        // Destination drop pin
                        Marker(
                          point: widget.to,
                          width: 44,
                          height: 44,
                          child: _PinBadge(
                            icon: Icons.home_rounded,
                            color: FDColors.red,
                            tooltip: widget.toLabel,
                          ),
                        ),
                        // Moving driver / tanker marker along exact road
                        Marker(
                          point: _currentDriver,
                          width: 48,
                          height: 48,
                          child: _PinBadge(
                            icon: widget.isTanker
                                ? Icons.local_shipping_rounded
                                : Icons.delivery_dining_rounded,
                            color: widget.isTanker ? FDColors.amber : FDColors.blue,
                            tooltip: widget.fromLabel,
                            pulse: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Top ETA & Distance chip
                Positioned(
                  top: 10,
                  left: 10,
                  right: 10,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: _loading
                            ? const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Loading exact road route...',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: FDColors.navy),
                                  ),
                                ],
                              )
                            : _route == null
                                ? const Text(
                                    'Offline — tap refresh to load road route',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: FDColors.red),
                                  )
                                : Text(
                                    '🛣 ${remKm.toStringAsFixed(1)} km · ETA $remMin min (Exact Road)',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: FDColors.navy,
                                    ),
                                  ),
                      ),
                      const Spacer(),
                      Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        elevation: 2,
                        child: IconButton(
                          icon: const Icon(Icons.refresh, size: 18, color: FDColors.blue),
                          onPressed: _loadRoute,
                          tooltip: 'Refresh road route',
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom action chips
                if (widget.allowSimulate && _route != null)
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _simTimer != null ? FDColors.red : FDColors.navy,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      onPressed: _toggleSimulate,
                      icon: Icon(_simTimer != null ? Icons.stop : Icons.play_arrow, size: 16),
                      label: Text(_simTimer != null ? 'Stop Demo' : 'Simulate Road Travel'),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_route != null && _route!.steps.isNotEmpty) ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: () => setState(() => _showSteps = !_showSteps),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                children: [
                  const Icon(Icons.turn_right_rounded, size: 18, color: FDColors.blue),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${_route!.steps.length} turn-by-turn road steps',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: FDColors.blue),
                    ),
                  ),
                  Icon(_showSteps ? Icons.expand_less : Icons.expand_more, color: FDColors.blue),
                ],
              ),
            ),
          ),
          if (_showSteps)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: FDColors.line),
              ),
              child: Column(
                children: _route!.steps.take(10).map((s) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.navigation_outlined, size: 14, color: FDColors.muted),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.instruction,
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                        Text(
                          '${s.distanceM.round()} m',
                          style: const TextStyle(fontSize: 11.5, color: FDColors.muted),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ],
    );
  }
}

class _PinBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final bool pulse;

  const _PinBadge({
    required this.icon,
    required this.color,
    required this.tooltip,
    this.pulse = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: pulse ? 0.5 : 0.3),
              blurRadius: pulse ? 14 : 8,
              spreadRadius: pulse ? 2 : 0,
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
