import 'question.dart';

class StudyNotebook {
  const StudyNotebook({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory StudyNotebook.fromJson(Object? value) {
    final json = _asMap(value, 'notebook');
    return StudyNotebook(
      id: _requiredString(json, 'id'),
      name: _requiredString(json, 'name'),
      createdAt: _requiredDate(json, 'createdAt'),
      updatedAt: _requiredDate(json, 'updatedAt'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}

class AnswerRecord {
  const AnswerRecord({
    required this.id,
    required this.questionId,
    required this.subject,
    required this.selectedOptionId,
    required this.isCorrect,
    required this.answeredAt,
    required this.questionStem,
  });

  final String id;
  final String questionId;
  final StudySubject subject;
  final String selectedOptionId;
  final bool isCorrect;
  final DateTime answeredAt;
  final String questionStem;

  factory AnswerRecord.fromJson(Object? value) {
    final json = _asMap(value, 'answer');
    final isCorrect = json['isCorrect'];
    if (isCorrect is! bool) {
      throw const FormatException('Answer isCorrect must be a boolean.');
    }
    return AnswerRecord(
      id: _requiredString(json, 'id'),
      questionId: _requiredString(json, 'questionId'),
      subject: StudySubject.fromJson(json['subject']),
      selectedOptionId: _requiredString(json, 'selectedOptionId'),
      isCorrect: isCorrect,
      answeredAt: _requiredDate(json, 'answeredAt'),
      questionStem: _requiredString(json, 'questionStem'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'questionId': questionId,
    'subject': subject.name,
    'selectedOptionId': selectedOptionId,
    'isCorrect': isCorrect,
    'answeredAt': answeredAt.toIso8601String(),
    'questionStem': questionStem,
  };
}

class WrongQuestionRecord {
  const WrongQuestionRecord({
    required this.questionId,
    required this.subject,
    required this.firstWrongAt,
    required this.lastWrongAt,
    required this.wrongCount,
    this.resolvedAt,
  });

  final String questionId;
  final StudySubject subject;
  final DateTime firstWrongAt;
  final DateTime lastWrongAt;
  final int wrongCount;
  final DateTime? resolvedAt;

  bool get isActive => resolvedAt == null;

  factory WrongQuestionRecord.fromJson(Object? value) {
    final json = _asMap(value, 'wrong question');
    final wrongCount = json['wrongCount'];
    if (wrongCount is! int || wrongCount < 1) {
      throw const FormatException('Wrong question count must be positive.');
    }
    return WrongQuestionRecord(
      questionId: _requiredString(json, 'questionId'),
      subject: StudySubject.fromJson(json['subject']),
      firstWrongAt: _requiredDate(json, 'firstWrongAt'),
      lastWrongAt: _requiredDate(json, 'lastWrongAt'),
      wrongCount: wrongCount,
      resolvedAt: _optionalDate(json, 'resolvedAt'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'questionId': questionId,
    'subject': subject.name,
    'firstWrongAt': firstWrongAt.toIso8601String(),
    'lastWrongAt': lastWrongAt.toIso8601String(),
    'wrongCount': wrongCount,
    'resolvedAt': resolvedAt?.toIso8601String(),
  };
}

class LocalStudyState {
  LocalStudyState({
    List<StudyNotebook> notebooks = const <StudyNotebook>[],
    List<StudyQuestion> customQuestions = const <StudyQuestion>[],
    List<AnswerRecord> answerHistory = const <AnswerRecord>[],
    List<WrongQuestionRecord> wrongQuestions = const <WrongQuestionRecord>[],
    Map<StudySubject, int> practicePositions = const <StudySubject, int>{},
  }) : notebooks = List<StudyNotebook>.unmodifiable(notebooks),
       customQuestions = List<StudyQuestion>.unmodifiable(customQuestions),
       answerHistory = List<AnswerRecord>.unmodifiable(answerHistory),
       wrongQuestions = List<WrongQuestionRecord>.unmodifiable(wrongQuestions),
       practicePositions = Map<StudySubject, int>.unmodifiable(
         practicePositions,
       );

  static const schemaVersion = 1;

  final List<StudyNotebook> notebooks;
  final List<StudyQuestion> customQuestions;
  final List<AnswerRecord> answerHistory;
  final List<WrongQuestionRecord> wrongQuestions;
  final Map<StudySubject, int> practicePositions;

  LocalStudyState copyWith({
    List<StudyNotebook>? notebooks,
    List<StudyQuestion>? customQuestions,
    List<AnswerRecord>? answerHistory,
    List<WrongQuestionRecord>? wrongQuestions,
    Map<StudySubject, int>? practicePositions,
  }) {
    return LocalStudyState(
      notebooks: notebooks ?? this.notebooks,
      customQuestions: customQuestions ?? this.customQuestions,
      answerHistory: answerHistory ?? this.answerHistory,
      wrongQuestions: wrongQuestions ?? this.wrongQuestions,
      practicePositions: practicePositions ?? this.practicePositions,
    );
  }

  factory LocalStudyState.empty() => LocalStudyState();

  factory LocalStudyState.fromJson(Object? value) {
    final json = _asMap(value, 'study state');
    if (json['schemaVersion'] != schemaVersion) {
      throw FormatException(
        'Unsupported study state schema: ${json['schemaVersion']}',
      );
    }
    final positionsJson = _asMap(
      json['practicePositions'],
      'practice positions',
    );
    final positions = <StudySubject, int>{};
    for (final entry in positionsJson.entries) {
      final subject = StudySubject.fromJson(entry.key);
      if (entry.value is! int || (entry.value as int) < 0) {
        throw const FormatException('Practice position must be non-negative.');
      }
      positions[subject] = entry.value as int;
    }
    return LocalStudyState(
      notebooks: _listOf(json, 'notebooks', StudyNotebook.fromJson),
      customQuestions: _listOf(json, 'customQuestions', StudyQuestion.fromJson),
      answerHistory: _listOf(json, 'answerHistory', AnswerRecord.fromJson),
      wrongQuestions: _listOf(
        json,
        'wrongQuestions',
        WrongQuestionRecord.fromJson,
      ),
      practicePositions: positions,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'schemaVersion': schemaVersion,
    'notebooks': notebooks.map((notebook) => notebook.toJson()).toList(),
    'customQuestions': customQuestions
        .map((question) => question.toJson())
        .toList(),
    'answerHistory': answerHistory.map((answer) => answer.toJson()).toList(),
    'wrongQuestions': wrongQuestions.map((wrong) => wrong.toJson()).toList(),
    'practicePositions': <String, int>{
      for (final entry in practicePositions.entries)
        entry.key.name: entry.value,
    },
  };
}

List<T> _listOf<T>(
  Map<String, Object?> json,
  String key,
  T Function(Object?) decode,
) {
  final value = json[key];
  if (value is! List) {
    throw FormatException('$key must be a list.');
  }
  return value.map(decode).toList();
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

DateTime _requiredDate(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String) {
    throw FormatException('$key must be an ISO date string.');
  }
  return DateTime.parse(value);
}

DateTime? _optionalDate(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! String) {
    throw FormatException('$key must be an ISO date string or null.');
  }
  return DateTime.parse(value);
}
