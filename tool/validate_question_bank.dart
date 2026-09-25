import 'dart:convert';
import 'dart:io';

const _expectedPerSubject = 2000;
const _subjects = <String>{'subject1', 'subject4'};

void main() {
  final file = File('assets/question_bank.json');
  if (!file.existsSync()) {
    stderr.writeln('Question bank not found: ${file.path}');
    exitCode = 1;
    return;
  }

  final decoded = jsonDecode(file.readAsStringSync());
  if (decoded is! Map<String, dynamic> ||
      decoded['schemaVersion'] != 1 ||
      decoded['sourceLabel'] != '原创训练题 · 非官方' ||
      decoded['questions'] is! List<dynamic>) {
    stderr.writeln('Question bank header is invalid.');
    exitCode = 1;
    return;
  }

  final questions = decoded['questions'] as List<dynamic>;
  final errors = <String>[];
  final ids = <String>{};
  final stems = <String>{};
  final subjectCounts = <String, int>{};
  final categoryCounts = <String, int>{};
  final typeCounts = <String, int>{};

  for (var index = 0; index < questions.length; index++) {
    final value = questions[index];
    if (value is! Map<String, dynamic>) {
      errors.add('Question $index is not an object.');
      continue;
    }

    final id = value['id'];
    final subject = value['subject'];
    final category = value['category'];
    final type = value['type'];
    final stem = value['stem'];
    final explanation = value['explanation'];
    final correctOptionId = value['correctOptionId'];
    final options = value['options'];

    if (id is! String || id.isEmpty) {
      errors.add('Question $index has no ID.');
    } else if (!ids.add(id)) {
      errors.add('Duplicate question ID: $id');
    }
    if (subject is! String || !_subjects.contains(subject)) {
      errors.add('Question $index has invalid subject.');
    } else {
      subjectCounts.update(subject, (count) => count + 1, ifAbsent: () => 1);
    }
    if (category is! String || category.trim().isEmpty) {
      errors.add('Question $index has no category.');
    } else {
      categoryCounts.update(category, (count) => count + 1, ifAbsent: () => 1);
    }
    if (type is! String || !{'judgement', 'singleChoice'}.contains(type)) {
      errors.add('Question $index has invalid type.');
    } else {
      typeCounts.update(type, (count) => count + 1, ifAbsent: () => 1);
    }
    if (stem is! String || stem.trim().isEmpty) {
      errors.add('Question $index has no stem.');
    } else if (!stems.add(stem.trim())) {
      errors.add('Duplicate question stem: $stem');
    }
    if (explanation is! String || explanation.trim().isEmpty) {
      errors.add('Question $index has no explanation.');
    }
    if (value['isOfficial'] != false) {
      errors.add('Question $index is missing its non-official marker.');
    }

    if (options is! List<dynamic> || options.isEmpty) {
      errors.add('Question $index has no options.');
      continue;
    }
    final optionIds = <String>{};
    var validOptions = true;
    for (final option in options) {
      if (option is! Map<String, dynamic> ||
          option['id'] is! String ||
          (option['id'] as String).isEmpty ||
          option['text'] is! String ||
          (option['text'] as String).trim().isEmpty) {
        validOptions = false;
        continue;
      }
      if (!optionIds.add(option['id'] as String)) {
        errors.add('Question $index has duplicate option IDs.');
      }
    }
    if (!validOptions) {
      errors.add('Question $index has malformed options.');
    }
    if (correctOptionId is! String || !optionIds.contains(correctOptionId)) {
      errors.add('Question $index references a missing correct option.');
    }
    if (type == 'judgement' && options.length != 2) {
      errors.add('Judgement question $index must have two options.');
    }
    if (type == 'singleChoice' && options.length != 4) {
      errors.add('Single choice question $index must have four options.');
    }
  }

  if (questions.length != _expectedPerSubject * _subjects.length) {
    errors.add('Expected 4000 questions, got ${questions.length}.');
  }
  for (final subject in _subjects) {
    final count = subjectCounts[subject] ?? 0;
    if (count != _expectedPerSubject) {
      errors.add(
        'Expected $_expectedPerSubject $subject questions, got $count.',
      );
    }
  }
  if (categoryCounts.length < 5) {
    errors.add(
      'Expected at least five categories, got ${categoryCounts.length}.',
    );
  }
  if (typeCounts['judgement'] != 2000 || typeCounts['singleChoice'] != 2000) {
    errors.add('Expected 2000 judgement and 2000 single-choice questions.');
  }

  if (errors.isNotEmpty) {
    for (final error in errors.take(30)) {
      stderr.writeln(error);
    }
    if (errors.length > 30) {
      stderr.writeln('... and ${errors.length - 30} more errors.');
    }
    exitCode = 1;
    return;
  }

  stdout.writeln(
    'Valid: ${questions.length} questions, $subjectCounts, '
    '${categoryCounts.length} categories, $typeCounts.',
  );
}
