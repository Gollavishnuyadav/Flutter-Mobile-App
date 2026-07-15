class ProcessQuestion {
  final String id;
  final String formId;
  final String sectionId;
  final String questionText;
  final String description;
  final List<String> options;
  final bool isRequired;
  final bool showComments;
  final String internalColumnYesNo; // Maps to field_7
  final String internalColumnComments; // Maps to field_8
  final String answerToScore; // Maps to field_9

  String? selectedAnswer;
  String? comments;
  bool isAnswered = false;

  ProcessQuestion({
    required this.id,
    required this.formId,
    required this.sectionId,
    required this.questionText,
    required this.description,
    required this.options,
    required this.isRequired,
    required this.showComments,
    required this.internalColumnYesNo,
    required this.internalColumnComments,
    required this.answerToScore,
    this.selectedAnswer,
    this.comments,
    this.isAnswered = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'selectedAnswer': selectedAnswer,
    'comments': comments,
    'isAnswered': isAnswered,
  };

  factory ProcessQuestion.fromDraft(Map<String, dynamic> json, ProcessQuestion template) {
    return ProcessQuestion(
      id: template.id,
      formId: template.formId,
      sectionId: template.sectionId,
      questionText: template.questionText,
      description: template.description,
      options: template.options,
      isRequired: template.isRequired,
      showComments: template.showComments,
      internalColumnYesNo: template.internalColumnYesNo,
      internalColumnComments: template.internalColumnComments,
      answerToScore: template.answerToScore,
      selectedAnswer: json['selectedAnswer'],
      comments: json['comments'],
      isAnswered: json['isAnswered'] ?? false,
    );
  }
}
