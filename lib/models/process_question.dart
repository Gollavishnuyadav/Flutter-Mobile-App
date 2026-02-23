class ProcessQuestion {
  final int id;
  final String title;
  final String description;

  bool answered;
  String? answer;   // "Yes" or "No"
  int score;        // 0 or 1
  String? comments;

  ProcessQuestion({
    required this.id,
    required this.title,
    required this.description,
    this.answered = false,
    this.answer,
    this.score = 0,
    this.comments,
  });
}
