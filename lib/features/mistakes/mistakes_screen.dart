import 'package:flutter/material.dart';

import '../../models/question.dart';
import '../../models/study_state.dart';
import '../../state/study_controller.dart';
import '../practice/practice_screen.dart';

class MistakesScreen extends StatefulWidget {
  const MistakesScreen({super.key, required this.controller});

  final StudyController controller;

  @override
  State<MistakesScreen> createState() => _MistakesScreenState();
}

class _MistakesScreenState extends State<MistakesScreen> {
  bool _resolved = false;
  StudySubject? _subject;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final records = controller.wrongRecords(
      subject: _subject,
      resolved: _resolved,
    );
    final questions = records
        .map((record) => controller.questionById(record.questionId))
        .whereType<StudyQuestion>()
        .toList(growable: false);
    final activeQuestions = controller.wrongQuestions(
      subject: _subject,
      resolved: false,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('错题复习')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth > 720 ? 32.0 : 20.0;
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _MistakeMetric(
                            label: '待复习',
                            value: '${controller.activeWrongCount(_subject)}',
                            color: theme.colorScheme.error,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MistakeMetric(
                            label: '已掌握',
                            value: '${controller.masteredWrongCount(_subject)}',
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MistakeMetric(
                            label: '歷史答錯',
                            value: '${_historicalErrors(controller, _subject)}',
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          icon: Icon(Icons.replay),
                          label: Text('待复习'),
                        ),
                        ButtonSegment(
                          value: true,
                          icon: Icon(Icons.check_circle_outline),
                          label: Text('已掌握历史'),
                        ),
                      ],
                      selected: {_resolved},
                      onSelectionChanged: (selection) =>
                          setState(() => _resolved = selection.first),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('全部科目'),
                            selected: _subject == null,
                            onSelected: (_) => setState(() => _subject = null),
                          ),
                          const SizedBox(width: 8),
                          for (final subject in StudySubject.values) ...[
                            ChoiceChip(
                              label: Text(subject.label),
                              selected: _subject == subject,
                              onSelected: (_) =>
                                  setState(() => _subject = subject),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                    if (!_resolved && activeQuestions.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => _review(context, activeQuestions),
                        icon: const Icon(Icons.play_arrow),
                        label: Text('复习全部待复习题（${activeQuestions.length}）'),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: questions.isEmpty
                    ? _EmptyMistakes(resolved: _resolved)
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          horizontal,
                          4,
                          horizontal,
                          24,
                        ),
                        itemCount: questions.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final question = questions[index];
                          final record = records.firstWhere(
                            (item) => item.questionId == question.id,
                          );
                          return _WrongQuestionTile(
                            question: question,
                            record: record,
                            resolved: _resolved,
                            onTap: () => _review(context, [question]),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  int _historicalErrors(StudyController controller, StudySubject? subject) =>
      controller.answerHistory
          .where(
            (answer) =>
                !answer.isCorrect &&
                (subject == null || answer.subject == subject),
          )
          .length;

  Future<void> _review(
    BuildContext context,
    List<StudyQuestion> questions,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PracticeScreen(
          controller: widget.controller,
          questions: questions,
          title: '错题复习',
          reviewMode: true,
        ),
      ),
    );
  }
}

class _MistakeMetric extends StatelessWidget {
  const _MistakeMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _WrongQuestionTile extends StatelessWidget {
  const _WrongQuestionTile({
    required this.question,
    required this.record,
    required this.resolved,
    required this.onTap,
  });

  final StudyQuestion question;
  final WrongQuestionRecord record;
  final bool resolved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: resolved
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.errorContainer,
        foregroundColor: resolved
            ? theme.colorScheme.onPrimaryContainer
            : theme.colorScheme.onErrorContainer,
        child: Icon(resolved ? Icons.check : Icons.priority_high, size: 20),
      ),
      title: Text(question.stem, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          '${question.subject.label} · ${question.category} · 答错 ${record.wrongCount} 次 · 最近 ${_date(record.lastWrongAt)}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      trailing: IconButton(
        tooltip: resolved ? '查看题目' : '复习这道题',
        onPressed: onTap,
        icon: Icon(resolved ? Icons.visibility_outlined : Icons.play_arrow),
      ),
    );
  }
}

class _EmptyMistakes extends StatelessWidget {
  const _EmptyMistakes({required this.resolved});

  final bool resolved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              resolved ? Icons.history : Icons.check_circle_outline,
              size: 42,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              resolved ? '还没有已掌握的错题' : '当前没有待复习的错题',
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

String _date(DateTime value) =>
    '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
