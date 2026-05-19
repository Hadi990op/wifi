# MeshChat Production Architecture Blueprint

## 1) System Architecture

### Layers
1. **Presentation (Flutter)**
   - Chats list, conversation, nearby, groups, settings, profile.
   - State via Bloc/Riverpod.
2. **Domain**
   - Use-cases: send message, discover peers, create group, enqueue undelivered packet, acknowledge receipt.
3. **Data**
   - Repositories bridging encrypted DB + mesh transport.
4. **Core Mesh Runtime**
   - Peer discovery, session manager, routing engine, relay engine, DTN queue manager, dedup cache.
5. **Platform Service (Android)**
   - Foreground service controlling scanning, advertisements, and resilient reconnect.

### Runtime Components
- **IdentityManager**: generates/stores keypairs, peer fingerprints.
- **DiscoveryEngine**: combines Nearby + Wi-Fi Direct + LAN beacon fallback.
- **SessionManager**: secure session establishment and keepalive.
- **RoutingEngine**: route scoring, hop limits, relay selection.
- **PacketEngine**: chunking, signature verification, encryption envelopes.
- **DTNStore**: outgoing queue, TTL, retry policy.
- **SyncEngine**: opportunistic sync when peers appear.
- **NotificationEngine**: local notifications for messages/events.

## 2) Suggested Repository/Folder Structure

```text
lib/
  main.dart
  app/
    app.dart
    router.dart
    theme.dart
  core/
    crypto/
      key_manager.dart
      session_crypto.dart
      packet_signer.dart
    db/
      app_database.dart
      migrations.dart
      dao/
    identity/
      identity_manager.dart
      qr_identity_codec.dart
    transport/
      nearby_transport.dart
      wifi_direct_transport.dart
      hotspot_lan_transport.dart
      transport_bridge.dart
    mesh/
      peer_discovery_engine.dart
      mesh_node.dart
      routing_engine.dart
      relay_engine.dart
      dedup_cache.dart
      packet_protocol.dart
    dtn/
      message_queue.dart
      sync_engine.dart
      retry_scheduler.dart
    notifications/
      local_notification_service.dart
  features/
    auth/
    chats/
    contacts/
    groups/
    media/
    mesh_monitor/
    settings/
android/
  app/src/main/kotlin/.../
    MeshForegroundService.kt
    NearbyBridgePlugin.kt
    WifiDirectBridgePlugin.kt
docs/
  architecture.md
```

## 3) Networking Layer Design

### Transport Adapters
- **Nearby Connections API adapter**
  - Primary discovery + data channels where supported.
- **Wi-Fi Direct adapter**
  - High-throughput sockets for media/files.
- **Hotspot + LAN adapter**
  - Fallback for mixed device compatibility.

### Common Transport Interface
```dart
abstract class MeshTransport {
  Stream<PeerEvent> peerEvents();
  Stream<InboundFrame> inboundFrames();
  Future<void> start();
  Future<void> stop();
  Future<void> sendFrame(String peerId, List<int> bytes);
}
```

### Frame Types
- HELLO / IDENTITY
- SESSION_INIT / SESSION_ACK
- DATA
- ACK
- ROUTE_AD
- PING / PONG

## 4) Multi-Hop Mesh Routing Logic

### Route Model
- Maintain local route table:
  - destinationPeerId
  - nextHopPeerId
  - hopCount
  - lastSeenAt
  - qualityScore (RSSI, latency, delivery rate)

### Algorithm (MVP)
- Weighted shortest path with bounded hops (e.g., max 5).
- Gossip route advertisements periodically.
- Prefer freshest + highest quality route.
- Fallback to epidemic forwarding for DTN messages near expiry.

### Duplicate Prevention
- `packetId = blake3(senderId + counter + timestamp + payloadHash)`
- Maintain LRU/Bloom cache of recently seen packet IDs.
- Drop duplicates immediately.

### Relay Behavior
1. Validate packet signature.
2. Check dedup cache.
3. If destination self -> decrypt + deliver.
4. Else if TTL > 0 -> decrement TTL, choose next hop, re-forward.
5. If no route -> store in DTN queue.

## 5) End-to-End Encryption Flow

1. Device generates:
   - identity keypair (Ed25519)
   - static DH keypair (X25519)
2. Public identity exchanged via QR / local discovery handshake.
3. Session setup:
   - X25519 DH -> shared secret
   - HKDF -> root/session keys
4. Per-message encryption:
   - derive message key + nonce
   - encrypt payload with XChaCha20-Poly1305
   - sign envelope with Ed25519
5. Receiver verifies signature, decrypts, stores ciphertext+metadata safely.

> Optional advanced mode: adopt Signal Double Ratchet for forward secrecy and post-compromise security.

## 6) Database Schema (SQLCipher)

### Core tables
- `profiles(id, username, avatar_path, public_identity_key, created_at)`
- `peers(peer_id, username, avatar_path, trust_state, last_seen_at, capabilities)`
- `conversations(id, type, title, created_at, updated_at)`
- `conversation_members(conversation_id, peer_id, role, joined_at)`
- `messages(id, conversation_id, sender_peer_id, type, ciphertext_blob, plaintext_preview, sent_at, delivered_at, read_at, status)`
- `attachments(id, message_id, local_path, mime_type, size_bytes, checksum, transfer_state)`
- `outbox_queue(packet_id, destination_peer_id, payload_blob, priority, retries, next_retry_at, expires_at)`
- `route_cache(destination_peer_id, next_hop_peer_id, hop_count, quality_score, updated_at)`
- `receipts(message_id, peer_id, receipt_type, at_time)`
- `reactions(id, message_id, peer_id, emoji, created_at)`

## 7) Flutter Screen Set

- Splash / bootstrap
- Profile setup (username, avatar)
- Home (chat list)
- Conversation screen (text/media/voice/files + typing/read states)
- Nearby users + QR add
- Group create/manage
- Settings (theme, relay mode, battery profile)
- Mesh monitor (node count, route health, queue depth)

## 8) Background Services

### Android Foreground Mesh Service
Responsibilities:
- Keep discovery alive with adaptive scan windows.
- Maintain active sockets when app is backgrounded.
- Process outbound queue and inbound relays.
- Trigger notification events.

### WorkManager jobs
- Deferred retry processing.
- DB cleanup, compaction, dedup pruning.

## 9) MVP Delivery Plan (12 Weeks)

1. **Weeks 1-2**: Project scaffold, local profile, encrypted DB, chat UI skeleton.
2. **Weeks 3-4**: Nearby discovery + one-to-one text messaging.
3. **Weeks 5-6**: E2E session handshake, message signing, receipts.
4. **Weeks 7-8**: Wi-Fi Direct large file transfer + media picker + voice notes.
5. **Weeks 9-10**: Multi-hop relay, route cache, dedup, DTN queue.
6. **Weeks 11-12**: Group chats, reactions, typing indicators, mesh monitor, hardening.

## 10) Scalability & Hardening Roadmap

- Switch from basic ratchet to full Signal Double Ratchet.
- Pluggable transport abstraction for Bluetooth LE fallback.
- CRDT-based group state for conflict-free offline edits.
- Advanced routing (ETX-style link metric, congestion awareness).
- Chunk-level FEC for lossy links.
- Private set intersection for safer nearby discovery.
- Tamper-evident audit logs and secure enclave/StrongBox key storage.
- Integration test harness with emulator mesh simulation.

## 11) Production Engineering Checklist

- Threat modeling + key rotation design.
- Protocol versioning and migration paths.
- Battery and thermal profiling.
- ANR/crash monitoring (local logs exportable offline).
- Replay attack protection (nonce windows + signed counters).
- Backpressure policies for large media floods.
- Accessibility + RTL + localization.

