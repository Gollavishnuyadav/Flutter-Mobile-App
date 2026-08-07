import 'dart:convert';

class IdUtils {
  static String normalize(dynamic value) {
    if (value == null) return "";
    if (value is Map) {
      final val = value['LookupValue'] ?? value['LookupId'] ?? value['value'] ?? value['id'];
      if (val != null) return normalize(val);
    }
    String s = value.toString().trim();
    if (s.isEmpty) return "";
    if (s.contains('.')) {
      try {
        double? d = double.tryParse(s);
        if (d != null && d == d.toInt().toDouble()) {
          return d.toInt().toString();
        }
      } catch (_) {}
    }
    return s;
  }
}

class FormSection {
  final String id;
  final String formId;
  final String sectionName;
  final String sectionId;
  final List<dynamic> scoreStatus;
  final List<dynamic> colorStatus;
  final List<dynamic> iconChange;

  FormSection({
    required this.id,
    required this.formId,
    required this.sectionName,
    required this.sectionId,
    required this.scoreStatus,
    required this.colorStatus,
    required this.iconChange,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'formId': formId,
    'sectionName': sectionName,
    'sectionId': sectionId,
    'scoreStatus': scoreStatus,
    'colorStatus': colorStatus,
    'iconChange': iconChange,
  };

  factory FormSection.fromJson(Map<String, dynamic> json) {
    final fields = json['fields'] ?? json;
    List<dynamic> parseJsonList(dynamic data) {
      if (data == null) return [];
      if (data is List) return data;
      try {
        return jsonDecode(data.toString());
      } catch (e) {
        return [];
      }
    }
    return FormSection(
      id: json['id']?.toString() ?? '',
      formId: IdUtils.normalize(fields['FormID'] ?? json['formId']),
      sectionName: (fields['SectionName'] ?? json['sectionName'])?.toString() ?? '',
      sectionId: IdUtils.normalize(fields['SectionID'] ?? json['sectionId']),
      scoreStatus: parseJsonList(fields['ScoreStatusNew'] ?? fields['ScoreStatus'] ?? json['scoreStatus']),
      colorStatus: parseJsonList(fields['ColorStatus'] ?? json['colorStatus']),
      iconChange: parseJsonList(fields['IconChange'] ?? json['iconChange']),
    );
  }

  String getStatus(int totalNoCount) {
    String countStr = totalNoCount.toString();
    for (var item in scoreStatus) {
      if (item is Map) {
        if (item.containsKey(countStr)) return item[countStr].toString();
        for (var entry in item.entries) {
          if (entry.value.toString() == countStr) return entry.key.toString();
        }
      }
    }
    return 'Meets Expectations';
  }

  String getColorKey(int totalNoCount) {
    String countStr = totalNoCount.toString();
    for (var item in colorStatus) {
      if (item is Map && item.containsKey(countStr)) return item[countStr].toString();
    }
    return 'positive';
  }
}

class TemplateQuestion {
  final String id;
  final String formId;
  final String sectionId;
  final String questionText;
  final String description;
  final List<String> options;
  final bool isRequired;
  final bool showComments;
  final String internalColumnYesNo;
  final String internalColumnComments;
  final String answerToScore;
  final Map<String, int> scoringWeights;

  String? selectedAnswer;
  String? comments;
  bool isAnswered = false;

  TemplateQuestion({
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
    required this.scoringWeights,
  });

  bool get isCommentOnly => options.isEmpty;

  Map<String, dynamic> toJson() => {
    'id': id,
    'formId': formId,
    'sectionId': sectionId,
    'questionText': questionText,
    'description': description,
    'options': options,
    'isRequired': isRequired,
    'showComments': showComments,
    'internalColumnYesNo': internalColumnYesNo,
    'internalColumnComments': internalColumnComments,
    'answerToScore': answerToScore,
    'scoringWeights': scoringWeights,
  };

  static bool _toBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is num) return value == 1;
    if (value is Map) {
      value = value['Value'] ?? value['value'] ?? value['LookupValue'] ?? value;
    }
    String s = value.toString().toLowerCase().trim();
    return s == 'true' || s == 'yes' || s == '1' || s == 'checked';
  }

  factory TemplateQuestion.fromJson(Map<String, dynamic> json) {
    final fields = json['fields'] ?? json;
    
    List<String> parseOptions(dynamic data) {
      if (data == null) return [];
      if (data is List) return data.map((e) => e.toString()).toList();
      try {
        dynamic decoded = jsonDecode(data.toString());
        if (decoded is List) {
          return decoded.map((e) {
            if (e is Map) return (e['name'] ?? e['Label'] ?? '').toString();
            return e.toString();
          }).toList();
        }
      } catch (_) {}
      return [];
    }

    Map<String, int> parseWeights(dynamic data) {
      if (data == null) return {};
      try {
        dynamic decoded = data is String ? jsonDecode(data) : data;
        if (decoded is List && decoded.isNotEmpty && decoded[0] is Map) {
          Map<String, dynamic> first = decoded[0];
          return first.map((key, value) => MapEntry(key, int.tryParse(value.toString()) ?? 0));
        }
      } catch (_) {}
      return {};
    }

    String parseAnswerToScore(dynamic data) {
      if (data == null) return "No";
      String s = data.toString();
      if (s.contains('"')) {
        try {
          dynamic decoded = jsonDecode(s);
          if (decoded is List && decoded.isNotEmpty && decoded[0] is Map) {
            return decoded[0].keys.first;
          }
        } catch (_) {}
      }
      return s;
    }

    return TemplateQuestion(
      id: json['id']?.toString() ?? '',
      formId: IdUtils.normalize(fields['field_1'] ?? json['formId']),
      sectionId: IdUtils.normalize(fields['field_2'] ?? json['sectionId']),
      questionText: (fields['field_3'] ?? json['questionText'])?.toString() ?? '',
      description: (fields['field_4'] ?? json['description'])?.toString() ?? '',
      options: parseOptions(fields['field_5'] ?? json['options']),
      showComments: _toBool(fields['field_6']) || json['showComments'] == true,
      internalColumnYesNo: (fields['field_7'] ?? json['internalColumnYesNo'])?.toString() ?? '',
      internalColumnComments: (fields['field_8'] ?? json['internalColumnComments'])?.toString() ?? '',
      answerToScore: parseAnswerToScore(fields['field_9'] ?? json['answerToScore']),
      scoringWeights: parseWeights(fields['field_9'] ?? json['scoringWeights']),
      isRequired: _toBool(fields['field_12']) || json['isRequired'] == true,
    );
  }

  Map<String, dynamic> toDraftMap() {
    return {
      'id': id,
      'answer': selectedAnswer,
      'comments': comments,
      'isAnswered': isAnswered,
    };
  }

  void loadFromDraft(Map<String, dynamic> draft) {
    selectedAnswer = draft['answer'];
    comments = draft['comments'];
    isAnswered = draft['isAnswered'] ?? false;
  }
}
