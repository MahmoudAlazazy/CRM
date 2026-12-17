/// One file the AI answers from.
class KnowledgeFile {
  const KnowledgeFile({
    required this.name,
    required this.size,
    required this.uploadedAt,
  });

  final String name;
  final String size;
  final String uploadedAt;
}

/// One question the team taught the AI.
class KnowledgeQuestion {
  const KnowledgeQuestion({required this.question, required this.answer});

  final String question;
  final String answer;
}

/// One assist the AI gives the sales rep, with its switch.
class AssistantFeature {
  const AssistantFeature({
    required this.title,
    required this.body,
    required this.enabled,
  });

  final String title;
  final String body;
  final bool enabled;
}

/// One month figure on the usage screen.
class UsageFigure {
  const UsageFigure({
    required this.label,
    required this.value,
    required this.hint,
  });

  final String label;
  final String value;
  final String hint;
}
