import 'dart:async';

import '../models/models.dart';

class MockMeshService {
  final _threads = <ChatThread>[
    ChatThread(
      id: 't1',
      title: 'Alex',
      isGroup: false,
      lastMessage: 'See you at checkpoint B',
      updatedAt: DateTime.now().subtract(const Duration(minutes: 2)),
      unreadCount: 1,
    ),
    ChatThread(
      id: 't2',
      title: 'Rescue Team',
      isGroup: true,
      lastMessage: 'Relay node is stable now.',
      updatedAt: DateTime.now().subtract(const Duration(minutes: 6)),
      unreadCount: 0,
    ),
  ];

  final _messages = <String, List<ChatMessage>>{
    't1': [
      ChatMessage(
        id: 'm1',
        threadId: 't1',
        sender: 'Alex',
        body: 'Can you forward this map?',
        createdAt: DateTime.now().subtract(const Duration(minutes: 12)),
        isMine: false,
        isDelivered: true,
        isRead: true,
      ),
    ],
    't2': [
      ChatMessage(
        id: 'm2',
        threadId: 't2',
        sender: 'You',
        body: 'Copy. Relaying packets every 10 seconds.',
        createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
        isMine: true,
        isDelivered: true,
        isRead: true,
      ),
    ],
  };

  final _threadCtrl = StreamController<List<ChatThread>>.broadcast();
  final _peerCtrl = StreamController<List<NearbyPeer>>.broadcast();

  MockMeshService() {
    _threadCtrl.add(List.unmodifiable(_threads));
    _peerCtrl.add(_samplePeers());
  }

  Stream<List<ChatThread>> watchThreads() => _threadCtrl.stream;
  Stream<List<NearbyPeer>> watchPeers() => _peerCtrl.stream;

  List<ChatMessage> threadMessages(String threadId) =>
      List.unmodifiable(_messages[threadId] ?? []);

  void sendText({required String threadId, required String body}) {
    final list = _messages.putIfAbsent(threadId, () => []);
    list.add(
      ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        threadId: threadId,
        sender: 'You',
        body: body,
        createdAt: DateTime.now(),
        isMine: true,
        isDelivered: true,
        isRead: false,
      ),
    );

    final idx = _threads.indexWhere((t) => t.id == threadId);
    if (idx >= 0) {
      final t = _threads[idx];
      _threads[idx] = ChatThread(
        id: t.id,
        title: t.title,
        isGroup: t.isGroup,
        lastMessage: body,
        updatedAt: DateTime.now(),
        unreadCount: 0,
      );
      _threads.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      _threadCtrl.add(List.unmodifiable(_threads));
    }
  }

  List<NearbyPeer> _samplePeers() => const [
        NearbyPeer(id: 'p1', name: 'Nora', signalStrength: 82, hops: 1),
        NearbyPeer(id: 'p2', name: 'Mike Relay', signalStrength: 61, hops: 2),
        NearbyPeer(id: 'p3', name: 'Team Delta', signalStrength: 45, hops: 3),
      ];

  void dispose() {
    _threadCtrl.close();
    _peerCtrl.close();
  }
}
