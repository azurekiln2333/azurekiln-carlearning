import 'package:flutter/material.dart';

import 'features/home/home_screen.dart';
import 'features/mistakes/mistakes_screen.dart';
import 'features/notebooks/notebooks_screen.dart';
import 'state/study_controller.dart';

class StudyShell extends StatefulWidget {
  const StudyShell({super.key, required this.controller});

  final StudyController controller;

  @override
  State<StudyShell> createState() => _StudyShellState();
}

class _StudyShellState extends State<StudyShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              if (controller.persistenceError != null)
                MaterialBanner(
                  content: const Text('学习记录暂时未能保存，请检查设备存储空间。'),
                  leading: const Icon(Icons.save_outlined),
                  actions: [
                    TextButton(
                      onPressed: controller.clearPersistenceError,
                      child: const Text('知道了'),
                    ),
                  ],
                ),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: [
                    HomeScreen(controller: controller),
                    MistakesScreen(controller: controller),
                    NotebooksScreen(controller: controller),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: '学习',
            ),
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check),
              label: '错题',
            ),
            NavigationDestination(
              icon: Icon(Icons.library_books_outlined),
              selectedIcon: Icon(Icons.library_books),
              label: '自建题本',
            ),
          ],
        ),
      ),
    );
  }
}
