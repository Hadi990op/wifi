class MeshPacketEnvelope {
  MeshPacketEnvelope({
    required this.packetId,
    required this.source,
    required this.destination,
    required this.ttl,
    required this.hopCount,
    required this.timestamp,
    required this.signature,
    required this.ciphertext,
    this.sequence = 0,
    this.requiresAck = false,
    this.ackForPacketId,
  });

  final String packetId;
  final String source;
  final String destination;
  final int ttl;
  final int hopCount;
  final DateTime timestamp;
  final String signature;
  final List<int> ciphertext;
  final int sequence;
  final bool requiresAck;
  final String? ackForPacketId;

  bool get isAck => ackForPacketId != null;

  MeshPacketEnvelope copyWith({
    String? packetId,
    String? source,
    String? destination,
    int? ttl,
    int? hopCount,
    DateTime? timestamp,
    String? signature,
    List<int>? ciphertext,
    int? sequence,
    bool? requiresAck,
    String? ackForPacketId,
  }) {
    return MeshPacketEnvelope(
      packetId: packetId ?? this.packetId,
      source: source ?? this.source,
      destination: destination ?? this.destination,
      ttl: ttl ?? this.ttl,
      hopCount: hopCount ?? this.hopCount,
      timestamp: timestamp ?? this.timestamp,
      signature: signature ?? this.signature,
      ciphertext: ciphertext ?? this.ciphertext,
      sequence: sequence ?? this.sequence,
      requiresAck: requiresAck ?? this.requiresAck,
      ackForPacketId: ackForPacketId ?? this.ackForPacketId,
    );
  }
}

class RouteAdvertisement {
  RouteAdvertisement({
    required this.destination,
    required this.via,
    required this.rssi,
    required this.latencyMs,
    required this.successRate,
    DateTime? observedAt,
  }) : observedAt = observedAt ?? DateTime.now().toUtc();

  final String destination;
  final String via;
  final double rssi;
  final int latencyMs;
  final double successRate;
  final DateTime observedAt;
}
