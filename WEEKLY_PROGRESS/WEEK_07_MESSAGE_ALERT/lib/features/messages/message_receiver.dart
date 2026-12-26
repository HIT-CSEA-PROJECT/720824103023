import 'dart:async';

class IncomingMessage {
  const IncomingMessage({
    required this.sender,
    required this.body,
    required this.receivedAt,
  });

  final String sender;
  final String body;
  final DateTime receivedAt;
}

class SimulatedMessageReceiver {
  final StreamController<IncomingMessage> _messages =
      StreamController<IncomingMessage>.broadcast(sync: true);

  Stream<IncomingMessage> get messages => _messages.stream;

  void simulateIncomingMessage({
    required String sender,
    required String body,
  }) {
    _messages.add(
      IncomingMessage(
        sender: sender,
        body: body,
        receivedAt: DateTime.now(),
      ),
    );
  }

  Future<void> dispose() => _messages.close();
}
