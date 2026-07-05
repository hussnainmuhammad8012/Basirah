import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/confirmation_sheet.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/entities/day_to_day_task.dart';
import '../controllers/day_to_day_tasks_providers.dart';

class DayToDayTasksListScreen extends ConsumerWidget {
  const DayToDayTasksListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<DayToDayTask>> tasksAsync = ref.watch(allDayToDayTasksProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Day-to-day Tasks'),
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(text: 'Active'),
              Tab(text: 'Inactive'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.push(RouteNames.createDayToDayTask),
          tooltip: 'Add task template',
          child: const Icon(Icons.add),
        ),
        body: tasksAsync.when(
          loading: () => const LoadingView(),
          error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
          data: (List<DayToDayTask> tasks) {
            final List<DayToDayTask> activeTasks = tasks.where((DayToDayTask t) => t.isActive).toList();
            final List<DayToDayTask> inactiveTasks = tasks.where((DayToDayTask t) => !t.isActive).toList();

            return TabBarView(
              children: <Widget>[
                _TaskList(tasks: activeTasks, ref: ref),
                _TaskList(tasks: inactiveTasks, ref: ref),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({required this.tasks, required this.ref});

  final List<DayToDayTask> tasks;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return EmptyState(
        icon: Icons.repeat_outlined,
        title: 'No tasks found',
        message: 'Add routine tasks like workouts, meals, or schedule timings to track them.',
        actionLabel: 'Add task',
        onAction: () => context.push(RouteNames.createDayToDayTask),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: tasks.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (BuildContext context, int index) {
        final DayToDayTask task = tasks[index];
        final String? description = task.description;
        final String cleanDescription = description != null && description.trim().isNotEmpty
            ? (description.startsWith('[') ? 'Rich text description' : description)
            : 'No description';

        return BasirahCard(
          onTap: () => context.push(RouteNames.editDayToDayTaskPath(task.id)),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(task.title, style: AppTypography.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      cleanDescription,
                      style: AppTypography.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (String action) async {
                  if (action == 'edit') {
                    context.push(RouteNames.editDayToDayTaskPath(task.id));
                  } else if (action == 'toggle') {
                    await ref.read(toggleDayToDayTaskActiveUseCaseProvider)(task);
                  } else if (action == 'delete') {
                    final bool confirmed = await ConfirmationSheet.show(
                      context,
                      title: 'Delete task template?',
                      message: 'This will soft delete the template. Past daily logs remain.',
                      confirmLabel: 'Delete',
                      isDestructive: true,
                    );
                    if (confirmed) {
                      await ref
                          .read(dayToDayTasksRepositoryProvider)
                          .softDeleteTask(task.id, DateTime.now().toUtc());
                    }
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(value: 'edit', child: Text('Edit')),
                  PopupMenuItem<String>(
                    value: 'toggle',
                    child: Text(task.isActive ? 'Deactivate' : 'Activate'),
                  ),
                  const PopupMenuItem<String>(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
