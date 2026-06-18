import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/provider/task_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_tile.dart';

class ApiTasksScreen extends StatefulWidget {
  const ApiTasksScreen({super.key});

  @override
  State<ApiTasksScreen> createState() => _ApiTasksScreenState();
}

class _ApiTasksScreenState extends State<ApiTasksScreen> {
  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<TaskProvider>();
      if (provider.apiLoadState == ApiLoadState.idle) {
        provider.fetchApiTasks();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('API Tasks'),
        actions: [
          Consumer<TaskProvider>(
            builder: (_, provider, __) => IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Refresh',
              onPressed: provider.apiLoadState == ApiLoadState.loading
                  ? null
                  : provider.fetchApiTasks,
            ),
          ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          switch (provider.apiLoadState) {
            case ApiLoadState.idle:
            case ApiLoadState.loading:
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: colorScheme.primary),
                    const SizedBox(height: 16),
                    Text(
                      'Fetching tasks…',
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              );

            case ApiLoadState.error:
              return EmptyState(
                icon: Icons.wifi_off_rounded,
                title: 'Could not load tasks',
                subtitle: provider.apiError,
                action: FilledButton.icon(
                  onPressed: provider.fetchApiTasks,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              );

            case ApiLoadState.loaded:
              if (provider.apiTasks.isEmpty) {
                return const EmptyState(
                  icon: Icons.inbox_rounded,
                  title: 'No tasks found',
                  subtitle: 'The API returned no tasks.',
                );
              }

              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: provider.apiTasks.length,
                      itemBuilder: (context, index) {
                        final task = provider.apiTasks[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: TaskTile(
                            task: task,
                            onToggle: () =>
                                provider.toggleApiTaskStatus(task.id),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
          }
        },
      ),
    );
  }
}