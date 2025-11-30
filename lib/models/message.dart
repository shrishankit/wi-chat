class Message {
  final String text;
  final bool isSentByMe;
  final DateTime timestamp;

  Message({
    required this.text,
    required this.isSentByMe,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}
