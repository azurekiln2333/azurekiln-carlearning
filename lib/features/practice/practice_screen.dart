import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/question.dart';
import '../../state/study_controller.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.controller,
    required this.questions,
    required this.title,
    this.randomize = false,
    this.resumeFromProgress = false,
    this.reviewMode = false,
  });

  final StudyController controller;
  final List<StudyQuestion> questions;
  final String title;
  final bool randomize;
  final bool resumeFromProgress;
  final bool reviewMode;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late List<StudyQuestion> _questions;
  int _index = 0;
  String? _selectedOptionId;
  AnswerResult? _result;
  bool _saving = false;
  bool _finished = false;

  StudyQuestion? get _question =>
      _questions.isEmpty || _index >= _questions.length
      ? null
      : _questions[_index];

  @override
  void initState() {
    super.initState();
    _resetQuestions();
  }

  void _resetQuestions() {
    _questions = [...widget.questions];
    if (widget.randomize) _questions.shuffle(Random());
    if (widget.resumeFromProgress && _questions.isNotEmpty) {
      final subject = _questions.first.subject;
      _index = widget.controller.practicePosition(subject) % _questions.length;
    } else {
      _index = 0;
    }
    _selectedOptionId = null;
    _result = null;
    _finished = _questions.isEmpty;
  }

  void _select(String optionId) {
    if (_result != null || _saving) return;
    setState(() => _selectedOptionId = optionId);
  }

  Future<void> _submit() async {
    final question = _question;
    final selected = _selectedOptionId;
    if (question == null || selected == null || _result != null || _saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      final result = await widget.controller.answer(
        question.id,
        selected,
        advancePracticePosition:
            widget.resumeFromProgress &&
            !widget.reviewMode &&
            !question.isCustom,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _result = result;
        _saving = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('答案未能保存：$error')));
    }
  }

  void _next() {
    if (_saving || _result == null) return;
    setState(() {
      if (_index + 1 >= _questions.length) {
        _finished = true;
      } else {
        _index++;
        _selectedOptionId = null;
        _result = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final question = _question;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (!_finished && question != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Text('${_index + 1} / ${_questions.length}'),
              ),
            ),
        ],
      ),
      body: _finished || question == null
          ? _FinishedPanel(
              questions: _questions,
              reviewMode: widget.reviewMode,
              onRepeat: () => setState(_resetQuestions),
            )
          : SafeArea(
              top: false,
              child: Column(
                children: [
                  if (!widget.reviewMode)
                    LinearProgressIndicator(
                      value: (_index + 1) / _questions.length,
                      minHeight: 3,
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 760),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Chip(label: Text(question.subject.label)),
                                  Chip(label: Text(question.category)),
                                  Chip(
                                    label: Text(
                                      question.type == QuestionType.judgement
                                          ? '判断题'
                                          : '单选题',
                                    ),
                                  ),
                                ],
                              ),
                              if (!question.isOfficial) ...[
                                const SizedBox(height: 6),
                                Text(
                                  question.isCustom ? '自建题目' : '原创训练题 · 非官方',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Text(
                                question.stem,
                                style: theme.textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 20),
                              for (
                                var index = 0;
                                index < question.options.length;
                                index++
                              ) ...[
                                _OptionTile(
                                  indexLabel: _optionLabel(
                                    question.options[index].id,
                                  ),
                                  text: question.options[index].text,
                                  selected:
                                      question.options[index].id ==
                                      _selectedOptionId,
                                  correct:
                                      _result != null &&
                                      question.options[index].id ==
                                          _result!.correctOptionId,
                                  incorrectSelected:
                                      _result != null &&
                                      question.options[index].id ==
                                          _selectedOptionId &&
                                      !_result!.isCorrect,
                                  enabled: _result == null && !_saving,
                                  onTap: () =>
                                      _select(question.options[index].id),
                                ),
                                const SizedBox(height: 10),
                              ],
                              if (_result != null) ...[
                                const SizedBox(height: 8),
                                _AnswerFeedback(
                                  result: _result!,
                                  explanation: question.explanation,
                                  isCustom: question.isCustom,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  _PracticeActions(
                    selected: _selectedOptionId != null,
                    answered: _result != null,
                    saving: _saving,
                    onSubmit: _submit,
                    onNext: _next,
                    isLast: _index + 1 >= _questions.length,
                  ),
                ],
              ),
            ),
    );
  }
}

String _optionLabel(String id) {
  if (id == 'true') return '✓';
  if (id == 'false') return '×';
  return id;
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.indexLabel,
    required this.text,
    required this.selected,
    required this.correct,
    required this.incorrectSelected,
    required this.enabled,
    required this.onTap,
  });

  final String indexLabel;
  final String text;
  final bool selected;
  final bool correct;
  final bool incorrectSelected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = correct
        ? scheme.primary
        : incorrectSelected
        ? scheme.error
        : selected
        ? scheme.primary
        : scheme.onSurface;
    final background = correct
        ? scheme.primaryContainer.withValues(alpha: 0.55)
        : incorrectSelected
        ? scheme.errorContainer.withValues(alpha: 0.5)
        : selected
        ? scheme.secondaryContainer.withValues(alpha: 0.55)
        : scheme.surfaceContainerLow;
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected || correct || incorrectSelected
              ? foreground
              : scheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected || correct || incorrectSelected
                      ? foreground
                      : scheme.surfaceContainerHighest,
                ),
                child: correct
                    ? Icon(Icons.check, size: 18, color: scheme.onPrimary)
                    : Text(
                        indexLabel,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: selected || incorrectSelected || correct
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(text, style: theme.textTheme.bodyLarge),
                ),
              ),
              if (incorrectSelected)
                Icon(Icons.close, color: scheme.error, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerFeedback extends StatelessWidget {
  const _AnswerFeedback({
    required this.result,
    required this.explanation,
    required this.isCustom,
  });

  final AnswerResult result;
  final String explanation;
  final bool isCustom;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = result.isCorrect ? scheme.primary : scheme.error;
    final background = result.isCorrect
        ? scheme.primaryContainer
        : scheme.errorContainer;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                result.isCorrect ? Icons.check_circle : Icons.cancel,
                color: color,
              ),
              const SizedBox(width: 8),
              Text(
                result.isCorrect ? '回答正确' : '回答错误',
                style: theme.textTheme.titleMedium?.copyWith(color: color),
              ),
              if (isCustom) ...[
                const SizedBox(width: 8),
                Text('自建题目', style: theme.textTheme.labelMedium),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text('正确答案：${_optionLabel(result.correctOptionId)}'),
          const SizedBox(height: 6),
          Text(explanation, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _PracticeActions extends StatelessWidget {
  const _PracticeActions({
    required this.selected,
    required this.answered,
    required this.saving,
    required this.onSubmit,
    required this.onNext,
    required this.isLast,
  });

  final bool selected;
  final bool answered;
  final bool saving;
  final VoidCallback onSubmit;
  final VoidCallback onNext;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: SizedBox(
          width: double.infinity,
          child: answered
              ? FilledButton.icon(
                  onPressed: saving ? null : onNext,
                  icon: Icon(isLast ? Icons.done : Icons.arrow_forward),
                  label: Text(isLast ? '完成本轮' : '下一题'),
                )
              : FilledButton.icon(
                  onPressed: selected && !saving ? onSubmit : null,
                  icon: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(saving ? '正在保存' : '提交答案'),
                ),
        ),
      ),
    );
  }
}

class _FinishedPanel extends StatelessWidget {
  const _FinishedPanel({
    required this.questions,
    required this.reviewMode,
    required this.onRepeat,
  });

  final List<StudyQuestion> questions;
  final bool reviewMode;
  final VoidCallback onRepeat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                reviewMode ? Icons.fact_check : Icons.emoji_events_outlined,
                size: 44,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                questions.isEmpty ? '当前没有可练习的题目' : '本轮练习完成',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                reviewMode
                    ? '本轮 ${questions.length} 道题已完成，错题状态和答题历史已更新。'
                    : '本轮 ${questions.length} 道题已完成，学习进度已保存。',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              if (questions.isNotEmpty)
                FilledButton.icon(
                  onPressed: onRepeat,
                  icon: const Icon(Icons.replay),
                  label: const Text('再练一轮'),
                ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('返回'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
