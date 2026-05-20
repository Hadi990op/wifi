import 'dart:collection';

class DedupCache {
  DedupCache({
    this.maxEntries = 4096,
    this.bucketCount = 1 << 15,
  });

  final int maxEntries;
  final int bucketCount;
  final LinkedHashMap<String, DateTime> _lru = LinkedHashMap();
  late final List<bool> _bloom = List<bool>.filled(bucketCount, false);

  bool seen(String packetId) {
    final maybeSeenByBloom = _mightExist(packetId);
    if (!maybeSeenByBloom) {
      _remember(packetId);
      return false;
    }

    final existing = _lru.remove(packetId);
    if (existing == null) {
      _remember(packetId);
      return false;
    }

    _lru[packetId] = existing;
    return true;
  }

  void _remember(String packetId) {
    _markBloom(packetId);
    _lru[packetId] = DateTime.now().toUtc();
    while (_lru.length > maxEntries) {
      _lru.remove(_lru.keys.first);
    }
  }

  bool _mightExist(String value) {
    final a = value.hashCode.abs() % bucketCount;
    final b = Object.hash(value, value.length).abs() % bucketCount;
    return _bloom[a] && _bloom[b];
  }

  void _markBloom(String value) {
    final a = value.hashCode.abs() % bucketCount;
    final b = Object.hash(value, value.length).abs() % bucketCount;
    _bloom[a] = true;
    _bloom[b] = true;
  }
}
