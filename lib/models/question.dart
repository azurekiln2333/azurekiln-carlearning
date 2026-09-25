enum StudySubject {
  subject1('科目一'),
  subject4('科目四');

  const StudySubject(this.label);

  final String label;

  static StudySubject fromJson(Object? value) {
    return StudySubject.values.firstWhere(
      (subject) => subject.name == value,
      orElse: () => throw FormatException('Unknown subject: $value'),
    );
  }
}

enum QuestionType {
  judgement,
  singleChoice;

  static QuestionType fromJson(Object? value) {
    return QuestionType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => throw FormatException('Unknown question type: $value'),
    );
  }
}

class QuestionOption {
  const QuestionOption({required this.id, required this.text});

  final String id;
  final String text;

  factory QuestionOption.fromJson(Object? value) {
    final json = _asMap(value, 'option');
    return QuestionOption(
      id: _requiredString(json, 'id'),
      text: _requiredString(json, 'text'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{'id': id, 'text': text};
}

class StudyQuestion {
  StudyQuestion({
    required this.id,
    required this.subject,
    required this.category,
    required this.type,
    required this.stem,
    required List<QuestionOption> options,
    required this.correctOptionId,
    required this.explanation,
    required this.isOfficial,
    this.notebookId,
  }) : options = List<QuestionOption>.unmodifiable(options);

  final String id;
  final StudySubject subject;
  final String category;
  final QuestionType type;
  final String stem;
  final List<QuestionOption> options;
  final String correctOptionId;
  final String explanation;
  final bool isOfficial;
  final String? notebookId;

  bool get isCustom => notebookId != null;

  factory StudyQuestion.fromJson(Object? value) {
    final json = _asMap(value, 'question');
    final optionsJson = json['options'];
    if (optionsJson is! List) {
      throw const FormatException('Question options must be a list.');
    }
    final isOfficial = json['isOfficial'];
    if (isOfficial is! bool) {
      throw const FormatException('Question isOfficial must be a boolean.');
    }
    return StudyQuestion(
      id: _requiredString(json, 'id'),
      subject: StudySubject.fromJson(json['subject']),
      category: _requiredString(json, 'category'),
      type: QuestionType.fromJson(json['type']),
      stem: _requiredString(json, 'stem'),
      options: optionsJson.map(QuestionOption.fromJson).toList(),
      correctOptionId: _requiredString(json, 'correctOptionId'),
      explanation: _requiredString(json, 'explanation'),
      isOfficial: isOfficial,
      notebookId: _optionalString(json, 'notebookId'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'subject': subject.name,
    'category': category,
    'type': type.name,
    'stem': stem,
    'options': options.map((option) => option.toJson()).toList(),
    'correctOptionId': correctOptionId,
    'explanation': explanation,
    'isOfficial': isOfficial,
    if (notebookId != null) 'notebookId': notebookId,
  };
}

Map<String, Object?> _asMap(Object? value, String label) {
  if (value is! Map) {
    throw FormatException('$label must be an object.');
  }
  return Map<String, Object?>.from(value);
}

String _requiredString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('$key must be a non-empty string.');
  }
  return value;
}

String? _optionalString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('$key must be a non-empty string or null.');
  }
  return value;
}
