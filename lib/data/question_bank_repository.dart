import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/question.dart';

class QuestionBank {
  QuestionBank({
    required this.sourceLabel,
    required List<StudyQuestion> questions,
  }) : questions = List<StudyQuestion>.unmodifiable(questions);

  final String sourceLabel;
  final List<StudyQuestion> questions;
}

class QuestionBankRepository {
  QuestionBankRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  static const assetPath = 'assets/question_bank.json';
  final AssetBundle _bundle;

  Future<QuestionBank> load() async {
    final decoded = jsonDecode(await _bundle.loadString(assetPath));
    if (decoded is! Map<String, dynamic> ||
        decoded['schemaVersion'] != 1 ||
        decoded['sourceLabel'] != '原创训练题 · 非官方' ||
        decoded['questions'] is! List<dynamic>) {
      throw const FormatException('内置题库格式无效。');
    }

    final questions = (decoded['questions'] as List<dynamic>)
        .map(StudyQuestion.fromJson)
        .toList();
    final ids = <String>{};
    final stems = <String>{};
    final counts = <StudySubject, int>{};
    for (final question in questions) {
      if (!ids.add(question.id) || !stems.add(question.stem.trim())) {
        throw const FormatException('内置题库包含重复题目。');
      }
      if (question.isCustom || question.isOfficial) {
        throw const FormatException('内置题库来源标记无效。');
      }
      counts.update(question.subject, (count) => count + 1, ifAbsent: () => 1);
    }
    if (questions.length != 4000 ||
        counts[StudySubject.subject1] != 2000 ||
        counts[StudySubject.subject4] != 2000) {
      throw const FormatException('内置题库题量不完整。');
    }
    return QuestionBank(
      sourceLabel: decoded['sourceLabel'] as String,
      questions: questions,
    );
  }
}
