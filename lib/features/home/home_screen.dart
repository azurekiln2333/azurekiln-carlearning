import 'package:flutter/material.dart';

import '../../models/question.dart';
import '../../state/study_controller.dart';
import '../practice/practice_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final StudyController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('驾考学习')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth > 720 ? 32.0 : 20.0;
          return ListView(
            padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 28),
            children: [
              Text('选择科目', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                '按自己的节奏练习，答错的题会进入待复习。',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          controller.sourceLabel,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, size) {
                  final width = size.maxWidth > 720
                      ? (size.maxWidth - 16) / 2
                      : size.maxWidth;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: StudySubject.values
                        .map(
                          (subject) => SizedBox(
                            width: width,
                            child: _SubjectPanel(
                              subject: subject,
                              totalQuestions: controller
                                  .questionsForSubject(subject)
                                  .length,
                              answered: controller.answerCount(subject),
                              correct: controller.correctAnswerCount(subject),
                              wrongCount: controller.activeWrongCount(subject),
                              onPractice: (randomize) => _openPractice(
                                context,
                                subject,
                                randomize: randomize,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _SummaryMetric(
                      label: '待复习',
                      value: '${controller.activeWrongCount()}',
                      icon: Icons.replay,
                      color: theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryMetric(
                      label: '已掌握',
                      value: '${controller.masteredWrongCount()}',
                      icon: Icons.check_circle_outline,
                      color: theme.colorScheme.tertiary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryMetric(
                      label: '自建题目',
                      value: '${controller.customQuestions.length}',
                      icon: Icons.library_add_check_outlined,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('学习记录', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                '已作答 ${StudySubject.values.fold<int>(0, (sum, subject) => sum + controller.answerCount(subject))} 题 · '
                '累计答错 ${StudySubject.values.fold<int>(0, (sum, subject) => sum + controller.wrongAnswerCount(subject))} 次',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openPractice(
    BuildContext context,
    StudySubject subject, {
    required bool randomize,
  }) async {
    final questions = controller.questionsForSubject(subject);
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PracticeScreen(
          controller: controller,
          questions: questions,
          title: '${subject.label}练习',
          randomize: randomize,
          resumeFromProgress: !randomize,
        ),
      ),
    );
  }
}

class _SubjectPanel extends StatelessWidget {
  const _SubjectPanel({
    required this.subject,
    required this.totalQuestions,
    required this.answered,
    required this.correct,
    required this.wrongCount,
    required this.onPractice,
  });

  final StudySubject subject;
  final int totalQuestions;
  final int answered;
  final int correct;
  final int wrongCount;
  final ValueChanged<bool> onPractice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accuracy = answered == 0 ? 0 : (correct / answered * 100).round();
    final progress = totalQuestions == 0
        ? 0.0
        : (answered / totalQuestions).clamp(0.0, 1.0).toDouble();
    final icon = subject == StudySubject.subject1
        ? Icons.traffic_outlined
        : Icons.alt_route_outlined;
    final tint = subject == StudySubject.subject1
        ? theme.colorScheme.primary
        : theme.colorScheme.secondary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 24, color: tint),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(subject.label, style: theme.textTheme.titleLarge),
                ),
                Text('$totalQuestions 题', style: theme.textTheme.labelLarge),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: Text('已练 $answered 题')),
                Text('正确率 $accuracy%'),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress, minHeight: 6),
            const SizedBox(height: 10),
            Text(
              '待复习 $wrongCount 题',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => onPractice(false),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('顺序练习'),
                ),
                OutlinedButton.icon(
                  onPressed: () => onPractice(true),
                  icon: const Icon(Icons.shuffle),
                  label: const Text('随机练习'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 10),
            Text(value, style: theme.textTheme.titleLarge),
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
