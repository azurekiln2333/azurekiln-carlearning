import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/local_state_repository.dart';
import '../data/question_bank_repository.dart';
import '../models/question.dart';
import '../models/study_state.dart';

class AnswerResult {
  const AnswerResult({
    required this.isCorrect,
    required this.correctOptionId,
    required this.explanation,
  });

  final bool isCorrect;
  final String correctOptionId;
  final String explanation;
}

class StudyController extends ChangeNotifier {
  StudyController._({
    required QuestionBank questionBank,
    required LocalStudyState state,
    required LocalStateRepository stateRepository,
  }) : _questionBank = questionBank,
       _state = state,
       _stateRepository = stateRepository;

  static Future<StudyController> load({
    QuestionBankRepository? questionBankRepository,
    LocalStateRepository? stateRepository,
  }) async {
    final repository = stateRepository ?? LocalStateRepository();
    final questionBank =
        await (questionBankRepository ?? QuestionBankRepository()).load();
    final state = await repository.load();
    return StudyController._(
      questionBank: questionBank,
      state: state,
      stateRepository: repository,
    );
  }

  final QuestionBank _questionBank;
  final LocalStateRepository _stateRepository;
  LocalStudyState _state;
  Future<void> _saveTail = Future<void>.value();
  int _idSequence = 0;
  String? _persistenceError;

  String get sourceLabel => _questionBank.sourceLabel;
  LocalStudyState get state => _state;
  String? get persistenceError => _persistenceError;

  List<StudyNotebook> get notebooks => _state.notebooks;
  List<StudyQuestion> get customQuestions => _state.customQuestions;
  List<AnswerRecord> get answerHistory => _state.answerHistory;
  List<WrongQuestionRecord> get allWrongRecords => _state.wrongQuestions;

  List<StudyQuestion> questionsForSubject(StudySubject subject) => _questionBank
      .questions
      .where((question) => question.subject == subject)
      .toList(growable: false);

  List<StudyQuestion> questionsForNotebook(String notebookId) => _state
      .customQuestions
      .where((question) => question.notebookId == notebookId)
      .toList(growable: false);

  StudyQuestion? questionById(String id) {
    for (final question in _state.customQuestions) {
      if (question.id == id) return question;
    }
    for (final question in _questionBank.questions) {
      if (question.id == id) return question;
    }
    return null;
  }

  List<WrongQuestionRecord> wrongRecords({
    StudySubject? subject,
    required bool resolved,
  }) {
    final records = _state.wrongQuestions
        .where(
          (record) =>
              record.isActive != resolved &&
              (subject == null || record.subject == subject),
        )
        .toList();
    records.sort(
      (left, right) => right.lastWrongAt.compareTo(left.lastWrongAt),
    );
    return records;
  }

  List<StudyQuestion> wrongQuestions({
    StudySubject? subject,
    required bool resolved,
  }) => wrongRecords(subject: subject, resolved: resolved)
      .map((record) => questionById(record.questionId))
      .whereType<StudyQuestion>()
      .toList(growable: false);

  WrongQuestionRecord? wrongRecordFor(String questionId) {
    for (final record in _state.wrongQuestions) {
      if (record.questionId == questionId) return record;
    }
    return null;
  }

  int answerCount(StudySubject subject) =>
      _state.answerHistory.where((answer) => answer.subject == subject).length;

  int correctAnswerCount(StudySubject subject) => _state.answerHistory
      .where((answer) => answer.subject == subject && answer.isCorrect)
      .length;

  int wrongAnswerCount(StudySubject subject) => _state.answerHistory
      .where((answer) => answer.subject == subject && !answer.isCorrect)
      .length;

  int activeWrongCount([StudySubject? subject]) =>
      wrongRecords(subject: subject, resolved: false).length;

  int masteredWrongCount([StudySubject? subject]) =>
      wrongRecords(subject: subject, resolved: true).length;

  int practicePosition(StudySubject subject) =>
      _state.practicePositions[subject] ?? 0;

  Future<AnswerResult> answer(
    String questionId,
    String selectedOptionId, {
    bool advancePracticePosition = true,
  }) async {
    final question = questionById(questionId);
    if (question == null) throw StateError('題目已不存在。');
    if (!question.options.any((option) => option.id == selectedOptionId)) {
      throw ArgumentError.value(selectedOptionId, 'selectedOptionId');
    }

    final now = DateTime.now();
    final isCorrect = question.correctOptionId == selectedOptionId;
    final history = <AnswerRecord>[
      ..._state.answerHistory,
      AnswerRecord(
        id: _newId('answer'),
        questionId: question.id,
        subject: question.subject,
        selectedOptionId: selectedOptionId,
        isCorrect: isCorrect,
        answeredAt: now,
        questionStem: question.stem,
      ),
    ];
    final wrongQuestions = [..._state.wrongQuestions];
    final wrongIndex = wrongQuestions.indexWhere(
      (record) => record.questionId == question.id,
    );

    if (!isCorrect) {
      if (wrongIndex < 0) {
        wrongQuestions.add(
          WrongQuestionRecord(
            questionId: question.id,
            subject: question.subject,
            firstWrongAt: now,
            lastWrongAt: now,
            wrongCount: 1,
          ),
        );
      } else {
        final previous = wrongQuestions[wrongIndex];
        wrongQuestions[wrongIndex] = WrongQuestionRecord(
          questionId: previous.questionId,
          subject: previous.subject,
          firstWrongAt: previous.firstWrongAt,
          lastWrongAt: now,
          wrongCount: previous.wrongCount + 1,
        );
      }
    } else if (wrongIndex >= 0 && wrongQuestions[wrongIndex].isActive) {
      final previous = wrongQuestions[wrongIndex];
      wrongQuestions[wrongIndex] = WrongQuestionRecord(
        questionId: previous.questionId,
        subject: previous.subject,
        firstWrongAt: previous.firstWrongAt,
        lastWrongAt: previous.lastWrongAt,
        wrongCount: previous.wrongCount,
        resolvedAt: now,
      );
    }

    final positions = Map<StudySubject, int>.from(_state.practicePositions);
    if (advancePracticePosition) {
      positions.update(
        question.subject,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    await _update(
      _state.copyWith(
        answerHistory: history,
        wrongQuestions: wrongQuestions,
        practicePositions: positions,
      ),
    );
    return AnswerResult(
      isCorrect: isCorrect,
      correctOptionId: question.correctOptionId,
      explanation: question.explanation,
    );
  }

  Future<String> createNotebook(String name) async {
    final normalizedName = _validateNotebookName(name);
    _ensureNotebookNameAvailable(normalizedName);
    final now = DateTime.now();
    final id = _newId('notebook');
    await _update(
      _state.copyWith(
        notebooks: <StudyNotebook>[
          ..._state.notebooks,
          StudyNotebook(
            id: id,
            name: normalizedName,
            createdAt: now,
            updatedAt: now,
          ),
        ],
      ),
    );
    return id;
  }

  Future<void> renameNotebook(String notebookId, String name) async {
    final normalizedName = _validateNotebookName(name);
    _ensureNotebookNameAvailable(normalizedName, excludingId: notebookId);
    final index = _state.notebooks.indexWhere((book) => book.id == notebookId);
    if (index < 0) throw StateError('题本已不存在。');
    final now = DateTime.now();
    final books = [..._state.notebooks];
    final previous = books[index];
    books[index] = StudyNotebook(
      id: previous.id,
      name: normalizedName,
      createdAt: previous.createdAt,
      updatedAt: now,
    );
    await _update(_state.copyWith(notebooks: books));
  }

  Future<void> deleteNotebook(String notebookId) async {
    if (!_state.notebooks.any((book) => book.id == notebookId)) {
      throw StateError('题本已不存在。');
    }
    final removedIds = _state.customQuestions
        .where((question) => question.notebookId == notebookId)
        .map((question) => question.id)
        .toSet();
    await _update(
      _state.copyWith(
        notebooks: _state.notebooks
            .where((book) => book.id != notebookId)
            .toList(),
        customQuestions: _state.customQuestions
            .where((question) => question.notebookId != notebookId)
            .toList(),
        wrongQuestions: _state.wrongQuestions
            .where((record) => !removedIds.contains(record.questionId))
            .toList(),
      ),
    );
  }

  Future<String> saveCustomQuestion({
    String? questionId,
    required String notebookId,
    required StudySubject subject,
    required String category,
    required QuestionType type,
    required String stem,
    required List<String> optionTexts,
    required int correctOptionIndex,
    required String explanation,
  }) async {
    if (!_state.notebooks.any((book) => book.id == notebookId)) {
      throw StateError('请先选择一个有效题本。');
    }
    final normalizedCategory = _validateText(category, '类别', 40);
    final normalizedStem = _validateText(stem, '题干', 500);
    final normalizedExplanation = _validateText(explanation, '解析', 2000);
    final expectedOptions = type == QuestionType.judgement ? 2 : 4;
    if (optionTexts.length != expectedOptions ||
        optionTexts.any((option) => option.trim().isEmpty)) {
      throw ArgumentError('请填写 $expectedOptions 个有效选项。');
    }
    if (correctOptionIndex < 0 || correctOptionIndex >= optionTexts.length) {
      throw ArgumentError('请选择正确答案。');
    }

    final existingIndex = questionId == null
        ? -1
        : _state.customQuestions.indexWhere(
            (question) =>
                question.id == questionId && question.notebookId == notebookId,
          );
    if (questionId != null && existingIndex < 0) {
      throw StateError('自建题目已不存在。');
    }
    final id = questionId ?? _newId('custom');
    final optionIds = type == QuestionType.judgement
        ? const <String>['true', 'false']
        : const <String>['A', 'B', 'C', 'D'];
    final question = StudyQuestion(
      id: id,
      subject: subject,
      category: normalizedCategory,
      type: type,
      stem: normalizedStem,
      options: <QuestionOption>[
        for (var index = 0; index < optionTexts.length; index++)
          QuestionOption(id: optionIds[index], text: optionTexts[index].trim()),
      ],
      correctOptionId: optionIds[correctOptionIndex],
      explanation: normalizedExplanation,
      isOfficial: false,
      notebookId: notebookId,
    );
    final customQuestions = [..._state.customQuestions];
    if (existingIndex < 0) {
      customQuestions.add(question);
    } else {
      customQuestions[existingIndex] = question;
    }
    final wrongQuestions = [..._state.wrongQuestions];
    final wrongIndex = wrongQuestions.indexWhere(
      (record) => record.questionId == id,
    );
    if (wrongIndex >= 0) {
      final previous = wrongQuestions[wrongIndex];
      wrongQuestions[wrongIndex] = WrongQuestionRecord(
        questionId: previous.questionId,
        subject: subject,
        firstWrongAt: previous.firstWrongAt,
        lastWrongAt: previous.lastWrongAt,
        wrongCount: previous.wrongCount,
        resolvedAt: previous.resolvedAt,
      );
    }
    await _update(
      _state.copyWith(
        customQuestions: customQuestions,
        wrongQuestions: wrongQuestions,
        notebooks: _touchNotebook(notebookId),
      ),
    );
    return id;
  }

  Future<void> deleteCustomQuestion(String questionId) async {
    final exists = _state.customQuestions.any(
      (question) => question.id == questionId,
    );
    if (!exists) throw StateError('自建题目已不存在。');
    await _update(
      _state.copyWith(
        customQuestions: _state.customQuestions
            .where((question) => question.id != questionId)
            .toList(),
        wrongQuestions: _state.wrongQuestions
            .where((record) => record.questionId != questionId)
            .toList(),
      ),
    );
  }

  void clearPersistenceError() {
    _persistenceError = null;
    notifyListeners();
  }

  Future<void> _update(LocalStudyState state) async {
    _state = state;
    notifyListeners();
    final result = _saveTail
        .catchError((Object _) {})
        .then((_) => _stateRepository.save(state));
    _saveTail = result;
    try {
      await result;
      _persistenceError = null;
    } catch (error) {
      _persistenceError = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  List<StudyNotebook> _touchNotebook(String notebookId) {
    final now = DateTime.now();
    return _state.notebooks.map((book) {
      if (book.id != notebookId) return book;
      return StudyNotebook(
        id: book.id,
        name: book.name,
        createdAt: book.createdAt,
        updatedAt: now,
      );
    }).toList();
  }

  String _validateNotebookName(String value) =>
      _validateText(value, '题本名称', 40);

  String _validateText(String value, String label, int maxLength) {
    final normalized = value.trim();
    if (normalized.isEmpty || normalized.length > maxLength) {
      throw ArgumentError('$label需为 1 到 $maxLength 个字符。');
    }
    return normalized;
  }

  void _ensureNotebookNameAvailable(String name, {String? excludingId}) {
    final duplicated = _state.notebooks.any(
      (book) =>
          book.id != excludingId &&
          book.name.toLowerCase() == name.toLowerCase(),
    );
    if (duplicated) throw ArgumentError('已存在同名题本。');
  }

  String _newId(String prefix) {
    _idSequence++;
    return '$prefix-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-$_idSequence';
  }
}
