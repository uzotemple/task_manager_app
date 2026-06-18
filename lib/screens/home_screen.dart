import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/provider/task_provider.dart';
import 'package:task_management_app/screens/api_task_screen.dart';
import '../models/task_model.dart';
import '../widgets/task_tile.dart';
import '../widgets/empty_state.dart';
import '../screens/add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Task Manager'),
        centerTitle: false,
        actions: [
          // API tasks shortcut
          IconButton(
            icon: const Icon(Icons.cloud_download_rounded),
            tooltip: 'API Tasks',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ApiTasksScreen()),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Pending'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              // Stats row
              _StatsBar(provider: provider),
              // Tab content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _TaskListView(
                      tasks: provider.localTasks,
                      emptyIcon: Icons.task_alt_rounded,
                      emptyTitle: 'No tasks yet',
                      emptySubtitle:
                          'Tap the + button to create your first task.',
                    ),
                    _TaskListView(
                      tasks: provider.localTasks
                          .where((t) => t.status == TaskStatus.pending)
                          .toList(),
                      emptyIcon: Icons.done_all_rounded,
                      emptyTitle: 'All caught up!',
                      emptySubtitle: 'No pending tasks. Great job!',
                    ),
                    _TaskListView(
                      tasks: provider.localTasks
                          .where((t) => t.status == TaskStatus.completed)
                          .toList(),
                      emptyIcon: Icons.hourglass_empty_rounded,
                      emptyTitle: 'Nothing completed yet',
                      emptySubtitle:
                          'Complete some tasks and they will appear here.',
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddTaskScreen.show(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Task'),
      ),
    );
  }
}

// ── Stats bar ──────────────────────────────────────────────────────────────────

class _StatsBar extends StatelessWidget {
  final TaskProvider provider;
  const _StatsBar({required this.provider});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final total = provider.localTasks.length;
    final completed = provider.completedCount;
    final pending = provider.pendingCount;

    if (total == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: colorScheme.surfaceContainerHighest.withOpacity(0.4),
      child: Row(
        children: [
          _StatChip(
            label: 'Total',
            value: total,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: 'Pending',
            value: pending,
            color: colorScheme.tertiary,
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: 'Done',
            value: completed,
            color: Colors.green,
          ),
          const Spacer(),
          // Progress bar
          if (total > 0)
            SizedBox(
              width: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${((completed / total) * 100).round()}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: completed / total,
                    borderRadius: BorderRadius.circular(4),
                    backgroundColor: colorScheme.outlineVariant,
                    color: colorScheme.primary,
                    minHeight: 6,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _StatChip(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$value ',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: color,
                fontSize: 13,
              ),
            ),
            TextSpan(
              text: label,
              style: TextStyle(
                color: color.withOpacity(0.8),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Task list view ─────────────────────────────────────────────────────────────

class _TaskListView extends StatelessWidget {
  final List<Task> tasks;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;

  const _TaskListView({
    required this.tasks,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
  });

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return EmptyState(
        icon: emptyIcon,
        title: emptyTitle,
        subtitle: emptySubtitle,
      );
    }

    final provider = context.read<TaskProvider>();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TaskTile(
            task: task,
            onToggle: () => provider.toggleTaskStatus(task.id),
            onDelete: () => provider.deleteTask(task.id),
          ),
        );
      },
    );
  }
}