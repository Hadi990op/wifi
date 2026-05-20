import 'route_cache.dart';

class RoutingEngine {
  RoutingEngine(this._cache);

  final RouteCache _cache;

  void processRouteAdvertisement({
    required String destination,
    required String via,
    required double rssi,
    required int latencyMs,
    required double successRate,
  }) {
    _cache.applyAdvertisement(
      RouteAdvertisement(
        destination: destination,
        via: via,
        rssi: rssi,
        latencyMs: latencyMs,
        successRate: successRate,
      ),
    );
  }

  String? bestNextHop(String destination) {
    return _cache.bestRouteFor(destination)?.nextHop;
  }

  int get knownRoutes => _cache.count;
}
