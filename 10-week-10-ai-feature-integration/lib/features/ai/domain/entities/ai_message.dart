enum AiMessageRole { user, assistant }

class AiMessage {
  const AiMessage({
    required this.role,
    required this.text,
    required this.createdAt,
    this.isFallback = false,
  });

  final AiMessageRole role;
  final String text;
  final DateTime createdAt;
  final bool isFallback;
}
