class Message {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<String>? sources;

  Message({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.sources,
  });
}
