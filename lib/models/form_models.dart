import 'dart:convert';

class IdUtils {
  static String normalize(dynamic value) {
    if (value == null) return "";
    if (value is Map) {
      // Handle SharePoint Lookup fields
      final val = value['LookupValue'] ?? value['LookupId'] ?? value['value'] ?? value['id'];
      if (val != null) return normalize(val);
    }
    String s = value.toString().trim();
    if (s.isEmpty) return "";

    // Normalize numeric strings (e.g. "1.0" -> "1") to ensure string comparison works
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

  factory FormSection.fromJson(Map<String, dynamic> json) {
    final fields = json['fields'] ?? {};
    
    List<dynamic> parseJsonList(String? jsonStr) {
      if (jsonStr == null || jsonStr.isEmpty) return [];
      try {
        return jsonDecode(jsonStr);
      } catch (e) {
        return [];
      }
    }

    return FormSection(
      id: json['id']?.toString() ?? '',
      formId: IdUtils.normalize(fields['FormID']),
      sectionName: fields['SectionName']?.toString() ?? '',
      sectionId: IdUtils.normalize(fields['SectionID']),
      scoreStatus: parseJsonList(fields['ScoreStatusNew'] ?? fields['ScoreStatus']),
      colorStatus: parseJsonList(fields['ColorStatus']),
      iconChange: parseJsonList(fields['IconChange']),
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
      if (item is Map && item.containsKey(countStr)) {
        return item[countStr].toString();
      }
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
  final bool isRequired; // field_12
  final bool showComments; // field_6
  final bool showOptions; // field_15
  final String internalColumnYesNo; // field_7
  final String internalColumnComments; // field_8

  // State for the form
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
    required this.showOptions,
    required this.internalColumnYesNo,
    required this.internalColumnComments,
  });

  factory TemplateQuestion.fromJson(Map<String, dynamic> json) {
    final fields = json['fields'] ?? {};
    
    List<String> parseOptions(String? jsonStr) {
      if (jsonStr == null || jsonStr.trim().isEmpty) return [];
      try {
        final dynamic decoded = jsonDecode(jsonStr.trim());
        if (decoded is List) {
          return decoded.map((e) => (e['name'] ?? e['name '] ?? '').toString().trim()).where((e) => e.isNotEmpty).toList();
        }
        return [];
      } catch (e) {
        return [];
      }
    }

    bool parseBool(dynamic value, {bool defaultValue = false}) {
      if (value == null) return defaultValue;
      if (value is bool) return value;
      final str = value.toString().toLowerCase().trim();
      if (str == 'true' || str == '1' || str == 'yes') return true;
      if (str == 'false' || str == '0' || str == 'no') return false;
      return defaultValue;
    }

    return TemplateQuestion(
      id: json['id']?.toString() ?? '',
      formId: IdUtils.normalize(fields['field_1']),
      sectionId: IdUtils.normalize(fields['field_2']),
      questionText: fields['field_3']?.toString() ?? '',
      description: fields['field_4']?.toString() ?? '',
      options: parseOptions(fields['field_5']),
      isRequired: parseBool(fields['field_12']),
      showComments: parseBool(fields['field_6']),
      showOptions: parseBool(fields['field_15'], defaultValue: true),
      internalColumnYesNo: fields['field_7']?.toString() ?? '',
      internalColumnComments: fields['field_8']?.toString() ?? '',
    );
  }
}
