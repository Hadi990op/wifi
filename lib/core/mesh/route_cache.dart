import 'dart:collection';

import 'packet_protocol.dart';

class RouteRecord {
  RouteRecord({
    required this.destination,
    required this.nextHop,
    required this.score,
    required this.rssi,
    required this.latencyMs,
    required this.successRate,
    required this.updatedAt,
  });

  final String destination;
  final String nextHop;
  final double score;
  final double rssi;
  final int latencyMs;
  final double successRate;
  final DateTime updatedAt;
}

class RouteCache {
  RouteCache({
    this.maxEntries = 1024,
    this.staleAfter = const Duration(minutes: 5),
  });

  final int maxEntries;
  final Duration staleAfter;
  final LinkedHashMap<String, RouteRecord> _routes = LinkedHashMap();

  int get count => _routes.length;
  Iterable<RouteRecord> get routes => _routes.values;

  void applyAdvertisement(RouteAdvertisement advertisement) {
    final now = DateTime.now().toUtc();
    final score = _score(
      rssi: advertisement.rssi,
      latencyMs: advertisement.latencyMs,
      successRate: advertisement.successRate,
    );

    final current = _routes[advertisement.destination];
    if (current == null || score > current.score) {
      _routes[advertisement.destination] = RouteRecord(
        destination: advertisement.destination,
        nextHop: advertisement.via,
        score: score,
        rssi: advertisement.rssi,
        latencyMs: advertisement.latencyMs,
        successRate: advertisement.successRate,
        updatedAt: now,
      );
    }

    _evictStale(now);
    _evictOverflow();
  }

  RouteRecord? bestRouteFor(String destination) {
    final now = DateTime.now().toUtc();
    _evictStale(now);
    return _routes[destination];
  }

  void _evictStale(DateTime now) {
    final expiredKeys = <String>[];
    _routes.forEach((key, value) {
      if (now.difference(value.updatedAt) > staleAfter) {
        expiredKeys.add(key);
      }
    });
    for (final key in expiredKeys) {
      _routes.remove(key);
    }
  }

  void _evictOverflow() {
    while (_routes.length > maxEntries) {
      _routes.remove(_routes.keys.first);
    }
  }

  double _score({
    required double rssi,
    required int latencyMs,
    required double successRate,
  }) {
    final normalizedRssi = ((rssi + 100) / 70).clamp(0.0, 1.0);
    final normalizedLatency = (1 - (latencyMs / 1000)).clamp(0.0, 1.0);
    final normalizedSuccess = successRate.clamp(0.0, 1.0);

    return (0.45 * normalizedRssi) +
        (0.25 * normalizedLatency) +
        (0.30 * normalizedSuccess);
  }
}
