import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/question.dart';
import '../../models/study_state.dart';
import '../../state/study_controller.dart';
import '../practice/practice_screen.dart';

class NotebooksScreen extends StatelessWidget {
  const NotebooksScreen({super.key, required this.controller});

  final StudyController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notebooks = controller.notebooks;
    return Scaffold(
      appBar: AppBar(title: const Text('自建题本')),
      floatingActionButton: FloatingActionButton(
        tooltip: '新建题本',
        onPressed: () => _editNotebook(context),
        child: const Icon(Icons.add),
      ),
      body: notebooks.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.library_add_outlined,
                      size: 44,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text('还没有自建题本', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 6),
                    const Text('创建题本后，可以添加自己的错题和练习题。'),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => _editNotebook(context),
                      icon: const Icon(Icons.add),
                      label: const Text('新建题本'),
                    ),
                  ],
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final horizontal = constraints.maxWidth > 720 ? 32.0 : 20.0;
                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 88),
                  itemCount: notebooks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _NotebookTile(
                    controller: controller,
                    notebook: notebooks[index],
                    onOpen: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => NotebookDetailScreen(
                          controller: controller,
                          notebook: notebooks[index],
                        ),
                      ),
                    ),
                    onRename: () =>
                        _editNotebook(context, notebook: notebooks[index]),
                    onDelete: () => _deleteNotebook(context, notebooks[index]),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _editNotebook(
    BuildContext context, {
    StudyNotebook? notebook,
  }) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NotebookNameDialog(notebook: notebook),
    );
    if (name == null || !context.mounted) return;
    try {
      if (notebook == null) {
        await controller.createNotebook(name);
      } else {
        await controller.renameNotebook(notebook.id, name);
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('题本未能保存：$error')));
      }
    }
  }

  Future<void> _deleteNotebook(
    BuildContext context,
    StudyNotebook notebook,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除题本？'),
        content: Text('删除“${notebook.name}”及其中的自建题目。答题历史仍会保留。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await controller.deleteNotebook(notebook.id);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('题本未能删除：$error')));
      }
    }
  }
}

class _NotebookTile extends StatelessWidget {
  const _NotebookTile({
    required this.controller,
    required this.notebook,
    required this.onOpen,
    required this.onRename,
    required this.onDelete,
  });

  final StudyController controller;
  final StudyNotebook notebook;
  final VoidCallback onOpen;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = controller.questionsForNotebook(notebook.id).length;
    return Card(
      child: ListTile(
        onTap: onOpen,
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          foregroundColor: theme.colorScheme.onSecondaryContainer,
          child: const Icon(Icons.folder_outlined),
        ),
        title: Text(notebook.name),
        subtitle: Text('$count 道题 · 更新于 ${_shortDate(notebook.updatedAt)}'),
        trailing: PopupMenuButton<String>(
          tooltip: '题本操作',
          onSelected: (action) {
            if (action == 'rename') onRename();
            if (action == 'delete') onDelete();
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'rename',
              child: Row(
                children: [
                  Icon(Icons.edit_outlined),
                  SizedBox(width: 10),
                  Text('重命名'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline),
                  SizedBox(width: 10),
                  Text('删除'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotebookNameDialog extends StatefulWidget {
  const _NotebookNameDialog({this.notebook});

  final StudyNotebook? notebook;

  @override
  State<_NotebookNameDialog> createState() => _NotebookNameDialogState();
}

class _NotebookNameDialogState extends State<_NotebookNameDialog> {
  late final TextEditingController _nameController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.notebook?.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty || name.length > 40) {
      setState(() => _error = '名称需为 1 到 40 个字符。');
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.notebook == null ? '新建题本' : '重命名题本'),
      content: TextField(
        controller: _nameController,
        autofocus: true,
        maxLength: 40,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
        onChanged: (_) => setState(() => _error = null),
        decoration: InputDecoration(labelText: '题本名称', errorText: _error),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: _save, child: const Text('保存')),
      ],
    );
  }
}

class NotebookDetailScreen extends StatelessWidget {
  const NotebookDetailScreen({
    super.key,
    required this.controller,
    required this.notebook,
  });

  final StudyController controller;
  final StudyNotebook notebook;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final questions = controller.questionsForNotebook(notebook.id);
        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(notebook.name),
            actions: [
              IconButton(
                tooltip: '练习题本',
                onPressed: questions.isEmpty
                    ? null
                    : () => _practice(context, questions),
                icon: const Icon(Icons.play_circle_outline),
              ),
              IconButton(
                tooltip: '添加题目',
                onPressed: () => _editQuestion(context),
                icon: const Icon(Icons.add),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: questions.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.post_add_outlined,
                          size: 42,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text('这个题本还没有题目', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => _editQuestion(context),
                          icon: const Icon(Icons.add),
                          label: const Text('添加题目'),
                        ),
                      ],
                    ),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final horizontal = constraints.maxWidth > 720 ? 32.0 : 20.0;
                    return ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        horizontal,
                        12,
                        horizontal,
                        24,
                      ),
                      itemCount: questions.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) => _CustomQuestionTile(
                        question: questions[index],
                        onEdit: () =>
                            _editQuestion(context, question: questions[index]),
                        onDelete: () =>
                            _deleteQuestion(context, questions[index]),
                      ),
                    );
                  },
                ),
          floatingActionButton: questions.isEmpty
              ? null
              : FloatingActionButton(
                  tooltip: '添加题目',
                  onPressed: () => _editQuestion(context),
                  child: const Icon(Icons.add),
                ),
        );
      },
    );
  }

  Future<void> _practice(
    BuildContext context,
    List<StudyQuestion> questions,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PracticeScreen(
          controller: controller,
          questions: questions,
          title: notebook.name,
        ),
      ),
    );
  }

  Future<void> _editQuestion(
    BuildContext context, {
    StudyQuestion? question,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _CustomQuestionDialog(
        controller: controller,
        notebookId: notebook.id,
        question: question,
      ),
    );
  }

  Future<void> _deleteQuestion(
    BuildContext context,
    StudyQuestion question,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除这道题？'),
        content: const Text('题目将从题本和待复习列表中移除，答题历史仍会保留。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await controller.deleteCustomQuestion(question.id);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('题目未能删除：$error')));
      }
    }
  }
}

class _CustomQuestionTile extends StatelessWidget {
  const _CustomQuestionTile({
    required this.question,
    required this.onEdit,
    required this.onDelete,
  });

  final StudyQuestion question;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onEdit,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      leading: CircleAvatar(
        child: Icon(
          question.type == QuestionType.judgement
              ? Icons.rule_outlined
              : Icons.list_alt_outlined,
        ),
      ),
      title: Text(question.stem, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text('${question.subject.label} · ${question.category}'),
      trailing: PopupMenuButton<String>(
        tooltip: '题目操作',
        onSelected: (value) {
          if (value == 'edit') onEdit();
          if (value == 'delete') onDelete();
        },
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit_outlined),
                SizedBox(width: 10),
                Text('编辑'),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline),
                SizedBox(width: 10),
                Text('删除'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomQuestionDialog extends StatefulWidget {
  const _CustomQuestionDialog({
    required this.controller,
    required this.notebookId,
    this.question,
  });

  final StudyController controller;
  final String notebookId;
  final StudyQuestion? question;

  @override
  State<_CustomQuestionDialog> createState() => _CustomQuestionDialogState();
}

class _CustomQuestionDialogState extends State<_CustomQuestionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _categoryController;
  late final TextEditingController _stemController;
  late final TextEditingController _explanationController;
  late StudySubject _subject;
  late QuestionType _type;
  late int _correctOptionIndex;
  late List<TextEditingController> _optionControllers;
  String? _saveError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final question = widget.question;
    _categoryController = TextEditingController(text: question?.category);
    _stemController = TextEditingController(text: question?.stem);
    _explanationController = TextEditingController(text: question?.explanation);
    _subject = question?.subject ?? StudySubject.subject1;
    _type = question?.type ?? QuestionType.judgement;
    _optionControllers = question == null
        ? _defaultOptions(_type)
        : question.options
              .map((option) => TextEditingController(text: option.text))
              .toList();
    _correctOptionIndex = question == null
        ? 0
        : question.options.indexWhere(
            (option) => option.id == question.correctOptionId,
          );
    if (_correctOptionIndex < 0) _correctOptionIndex = 0;
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _stemController.dispose();
    _explanationController.dispose();
    for (final option in _optionControllers) {
      option.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> _defaultOptions(QuestionType type) {
    final defaults = type == QuestionType.judgement
        ? const <String>['正确', '错误']
        : const <String>['', '', '', ''];
    return defaults.map((text) => TextEditingController(text: text)).toList();
  }

  void _changeType(QuestionType type) {
    if (_type == type) return;
    for (final option in _optionControllers) {
      option.dispose();
    }
    setState(() {
      _type = type;
      _optionControllers = _defaultOptions(type);
      _correctOptionIndex = 0;
      _saveError = null;
    });
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() != true || _saving) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await widget.controller.saveCustomQuestion(
        questionId: widget.question?.id,
        notebookId: widget.notebookId,
        subject: _subject,
        category: _categoryController.text,
        type: _type,
        stem: _stemController.text,
        optionTexts: _optionControllers.map((option) => option.text).toList(),
        correctOptionIndex: _correctOptionIndex,
        explanation: _explanationController.text,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = '保存失败：$error';
      });
    }
  }

  String? _requiredField(String? value, String label, int maximum) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) return '请输入$label。';
    if (normalized.length > maximum) return '$label不能超过 $maximum 个字符。';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = min(520.0, MediaQuery.sizeOf(context).width - 32);
    final height = min(760.0, MediaQuery.sizeOf(context).height - 40);
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        width: width,
        height: height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.question == null ? '添加题目' : '编辑题目',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: '关闭',
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text('科目', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    SegmentedButton<StudySubject>(
                      segments: const [
                        ButtonSegment(
                          value: StudySubject.subject1,
                          label: Text('科目一'),
                        ),
                        ButtonSegment(
                          value: StudySubject.subject4,
                          label: Text('科目四'),
                        ),
                      ],
                      selected: {_subject},
                      onSelectionChanged: (selection) =>
                          setState(() => _subject = selection.first),
                    ),
                    const SizedBox(height: 18),
                    Text('题型', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    SegmentedButton<QuestionType>(
                      segments: const [
                        ButtonSegment(
                          value: QuestionType.judgement,
                          label: Text('判断题'),
                        ),
                        ButtonSegment(
                          value: QuestionType.singleChoice,
                          label: Text('单选题'),
                        ),
                      ],
                      selected: {_type},
                      onSelectionChanged: (selection) =>
                          _changeType(selection.first),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _categoryController,
                      maxLength: 40,
                      decoration: const InputDecoration(labelText: '类别'),
                      validator: (value) => _requiredField(value, '类别', 40),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _stemController,
                      minLines: 2,
                      maxLines: 4,
                      maxLength: 500,
                      decoration: const InputDecoration(labelText: '题干'),
                      validator: (value) => _requiredField(value, '题干', 500),
                    ),
                    const SizedBox(height: 8),
                    Text('选项', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    for (
                      var index = 0;
                      index < _optionControllers.length;
                      index++
                    ) ...[
                      TextFormField(
                        key: ValueKey('option-$_type-$index'),
                        controller: _optionControllers[index],
                        maxLength: 200,
                        decoration: InputDecoration(
                          labelText: _optionLabel(index),
                        ),
                        validator: (value) =>
                            _requiredField(value, _optionLabel(index), 200),
                      ),
                      const SizedBox(height: 8),
                    ],
                    DropdownButtonFormField<int>(
                      initialValue: _correctOptionIndex,
                      decoration: const InputDecoration(labelText: '正确答案'),
                      items: [
                        for (
                          var index = 0;
                          index < _optionControllers.length;
                          index++
                        )
                          DropdownMenuItem(
                            value: index,
                            child: Text(_optionLabel(index)),
                          ),
                      ],
                      onChanged: (value) =>
                          setState(() => _correctOptionIndex = value ?? 0),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _explanationController,
                      minLines: 2,
                      maxLines: 4,
                      maxLength: 2000,
                      decoration: const InputDecoration(labelText: '解析'),
                      validator: (value) => _requiredField(value, '解析', 2000),
                    ),
                    if (_saveError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _saveError!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(_saving ? '保存中' : '保存题目'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _optionLabel(int index) => _type == QuestionType.judgement
      ? (index == 0 ? '正确' : '错误')
      : '选项 ${String.fromCharCode(65 + index)}';
}

String _shortDate(DateTime value) =>
    '${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
