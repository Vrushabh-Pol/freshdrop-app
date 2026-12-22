import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RouteStep {
  final String instruction;
  final double distanceM;
  final double durationS;

  const RouteStep({
    required this.instruction,
    required this.distanceM,
    required this.durationS,
  });
}

class ExactRoadRoute {
  final List<LatLng> points;
  final double distanceKm;
  final double durationMin;
  final List<RouteStep> steps;
  final bool isExactRoad;

  const ExactRoadRoute({
    required this.points,
    required this.distanceKm,
    required this.durationMin,
    required this.steps,
    required this.isExactRoad,
  });
}

/// 100% FREE Exact Road Routing Service powered by OpenStreetMap + OSRM.
/// Zero Google Maps billing, zero PHP backend required, zero straight lines!
class RouteService {
  static final Map<String, ExactRoadRoute> _cache = {};

  static Future<ExactRoadRoute?> fetchRoadRoute({
    required LatLng from,
    required LatLng to,
  }) async {
    final key =
        '${from.latitude.toStringAsFixed(4)},${from.longitude.toStringAsFixed(4)}->'
        '${to.latitude.toStringAsFixed(4)},${to.longitude.toStringAsFixed(4)}';
    if (_cache.containsKey(key)) return _cache[key];

    try {
      final uri = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${from.longitude},${from.latitude};${to.longitude},${to.latitude}'
        '?overview=full&geometries=geojson&steps=true',
      );
      final res = await http.get(uri, headers: {
        'User-Agent': 'FreshDrop-Firebase/2.0',
      }).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final routes = data['routes'] as List?;
        if (routes != null && routes.isNotEmpty) {
          final r0 = routes[0] as Map<String, dynamic>;
          final coords = r0['geometry']['coordinates'] as List;
          final pts = coords
              .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
              .toList();
          final stepsRaw = (r0['legs'] as List?)?.first['steps'] as List? ?? [];
          final steps = stepsRaw.map((st) {
            final man = st['maneuver'] as Map<String, dynamic>? ?? {};
            final name = (st['name'] ?? '').toString();
            final instr =
                '${man['type'] ?? 'continue'} ${man['modifier'] ?? ''}${name.isNotEmpty ? ' onto $name' : ''}'
                    .trim();
            return RouteStep(
              instruction: instr,
              distanceM: ((st['distance'] ?? 0) as num).toDouble(),
              durationS: ((st['duration'] ?? 0) as num).toDouble(),
            );
          }).toList();
          final result = ExactRoadRoute(
            points: pts,
            distanceKm: (((r0['distance'] ?? 0) as num).toDouble() / 1000.0),
            durationMin: (((r0['duration'] ?? 0) as num).toDouble() / 60.0),
            steps: steps,
            isExactRoad: true,
          );
          _cache[key] = result;
          return result;
        }
      }
    } catch (_) {}

    // Never draw a fake 2-point straight line.
    return null;
  }
}
