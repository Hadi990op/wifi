import 'dart:collection';

import 'dedup_cache.dart';
import 'packet_protocol.dart';
import 'routing_engine.dart';

abstract class SignatureVerifier {
  bool verify(MeshPacketEnvelope packet);
}

abstract class RelayTransport {
  void forward(String nextHop, MeshPacketEnvelope packet);
  void propagateAck(String packetId, String toPeer);
}

abstract class DtnQueue {
  void scheduleRetry(String packetId, String destination);
  void markDelivered(String packetId);
}

class MeshHealthMetrics {
  int connectedPeers = 0;
  int knownRoutes = 0;
  int relayCount = 0;
  final Map<String, int> dropReasons = <String, int>{};

  void markDrop(String reason) {
    dropReasons.update(reason, (count) => count + 1, ifAbsent: () => 1);
  }
}

class RelayEngine {
  RelayEngine({
    required this.localPeerId,
    required this.routing,
    required this.dedup,
    required this.signatureVerifier,
    required this.transport,
    required this.dtnQueue,
    this.clockSkew = const Duration(minutes: 3),
    this.replayWindow = 256,
  });

  final String localPeerId;
  final RoutingEngine routing;
  final DedupCache dedup;
  final SignatureVerifier signatureVerifier;
  final RelayTransport transport;
  final DtnQueue dtnQueue;
  final Duration clockSkew;
  final int replayWindow;

  final MeshHealthMetrics metrics = MeshHealthMetrics();
  final Map<String, int> _latestSeqBySource = <String, int>{};
  final Map<String, Set<int>> _recentSequences = <String, Set<int>>{};

  void updateConnectedPeers(int peers) {
    metrics.connectedPeers = peers;
    metrics.knownRoutes = routing.knownRoutes;
  }

  void handleInbound(MeshPacketEnvelope packet) {
    metrics.knownRoutes = routing.knownRoutes;

    if (!_isTimestampValid(packet.timestamp)) {
      metrics.markDrop('replay_timestamp');
      return;
    }

    if (!_isInReplayWindow(packet.source, packet.sequence)) {
      metrics.markDrop('replay_sequence');
      return;
    }

    if (!signatureVerifier.verify(packet)) {
      metrics.markDrop('invalid_signature');
      return;
    }

    if (dedup.seen(packet.packetId)) {
      metrics.markDrop('duplicate');
      return;
    }

    if (packet.isAck && packet.ackForPacketId != null) {
      dtnQueue.markDelivered(packet.ackForPacketId!);
      return;
    }

    if (packet.destination == localPeerId) {
      if (packet.requiresAck) {
        transport.propagateAck(packet.packetId, packet.source);
      }
      return;
    }

    if (packet.ttl <= 0) {
      metrics.markDrop('ttl_expired');
      return;
    }

    final nextHop = routing.bestNextHop(packet.destination);
    if (nextHop == null || nextHop == packet.source) {
      metrics.markDrop('no_route');
      dtnQueue.scheduleRetry(packet.packetId, packet.destination);
      return;
    }

    final forwarded = packet.copyWith(ttl: packet.ttl - 1, hopCount: packet.hopCount + 1);
    transport.forward(nextHop, forwarded);
    metrics.relayCount += 1;
  }

  bool _isTimestampValid(DateTime timestamp) {
    final now = DateTime.now().toUtc();
    final diff = now.difference(timestamp.toUtc()).abs();
    return diff <= clockSkew;
  }

  bool _isInReplayWindow(String source, int sequence) {
    final latest = _latestSeqBySource[source];
    if (latest == null) {
      _latestSeqBySource[source] = sequence;
      _recentSequences[source] = <int>{sequence};
      return true;
    }
    if (sequence > latest) {
      _latestSeqBySource[source] = sequence;
      _rememberSequence(source, sequence);
      return true;
    }
    if ((latest - sequence) > replayWindow) {
      return false;
    }
    final seenSet = _recentSequences.putIfAbsent(source, () => <int>{});
    if (seenSet.contains(sequence)) {
      return false;
    }
    _rememberSequence(source, sequence);
    return true;
  }

  void _rememberSequence(String source, int sequence) {
    final seenSet = _recentSequences.putIfAbsent(source, () => <int>{});
    seenSet.add(sequence);
    if (seenSet.length > replayWindow) {
      final sorted = SplayTreeSet<int>.from(seenSet);
      while (sorted.length > replayWindow) {
        sorted.remove(sorted.first);
      }
      _recentSequences[source] = sorted.toSet();
    }
  }
}
