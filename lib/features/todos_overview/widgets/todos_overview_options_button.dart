import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:javerage_todos/features/todos_overview/bloc/todos_overview_bloc.dart';

@visibleForTesting
enum TodosOverviewOption { toggleAll, clearCompleted }

class TodosOverviewOptionsButton extends StatelessWidget {
  const TodosOverviewOptionsButton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final todos = context.select((TodosOverviewBloc bloc) => bloc.state.todos);
    final hasTodos = todos.isNotEmpty;
    final completedTodosAmount = todos.where((todo) => todo.isCompleted).length;

    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: PopupMenuButton<TodosOverviewOption>(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 8,
        shadowColor: theme.colorScheme.primary.withOpacity(0.2),
        tooltip: 'Opciones',
        onSelected: (options) {
          HapticFeedback.selectionClick();
          switch (options) {
            case TodosOverviewOption.toggleAll:
              context.read<TodosOverviewBloc>().add(
                const TodosOverviewToggleAllRequested(),
              );
            case TodosOverviewOption.clearCompleted:
              context.read<TodosOverviewBloc>().add(
                const TodosOverviewClearCompletedRequested(),
              );
          }
        },
        itemBuilder: (context) {
          return [
            PopupMenuItem(
              value: TodosOverviewOption.toggleAll,
              enabled: hasTodos,
              child: Row(
                children: [
                  Icon(
                    completedTodosAmount == todos.length
                        ? Icons.radio_button_unchecked
                        : Icons.check_circle,
                    size: 20,
                    color: hasTodos 
                        ? theme.colorScheme.primary 
                        : theme.colorScheme.onSurface.withOpacity(0.4),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      completedTodosAmount == todos.length
                          ? 'Marcar todas como pendientes'
                          : 'Marcar todas como completadas',
                      style: TextStyle(
                        color: hasTodos 
                            ? theme.colorScheme.onSurface 
                            : theme.colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem(
              value: TodosOverviewOption.clearCompleted,
              enabled: hasTodos && completedTodosAmount > 0,
              child: Row(
                children: [
                  Icon(
                    Icons.clear_all,
                    size: 20,
                    color: (hasTodos && completedTodosAmount > 0)
                        ? Colors.red.shade600
                        : theme.colorScheme.onSurface.withOpacity(0.4),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Eliminar completadas',
                      style: TextStyle(
                        color: (hasTodos && completedTodosAmount > 0)
                            ? Colors.red.shade600
                            : theme.colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ];
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.primary.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Icon(
            Icons.more_vert_rounded,
            color: theme.colorScheme.primary,
            size: 20,
          ),
        ),
      ),
    );
  }
}
