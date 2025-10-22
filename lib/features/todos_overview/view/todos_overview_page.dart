import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:javerage_todos/features/edit_todo/view/edit_todo_page.dart';
import 'package:javerage_todos/features/todos_overview/bloc/todos_overview_bloc.dart';
import 'package:javerage_todos/features/todos_overview/models/models.dart';
import 'package:javerage_todos/features/todos_overview/widgets/widgets.dart';
import 'package:javerage_todos/l10n/l10n.dart';
import 'package:todos_repository/todos_repository.dart';

class TodosOverviewPage extends StatelessWidget {
  const TodosOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TodosOverviewBloc(
        todosRepository: context.read<TodosRepository>(),
      )..add(const TodosOverviewSubscriptionRequested()),
      child: const TodosOverviewView(),
    );
  }
}

class TodosOverviewView extends StatelessWidget {
  const TodosOverviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Mis Tareas'),
        actions: const [
          TodosOverviewFilterButton(),
          TodosOverviewOptionsButton(),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<TodosOverviewBloc, TodosOverviewState>(
          builder: (context, state) {
            if (state.todos.isEmpty) {
              if (state.status == TodosOverviewStatus.loading) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        strokeWidth: 3,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Cargando tareas...',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                );
              } else if (state.status != TodosOverviewStatus.success) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Algo salió mal',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No se pudieron cargar las tareas',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                );
              } else {
                return _buildEmptyState(context, state.filter);
              }
            }

            final filteredTodos = state.filteredTodos.toList();
            
            if (filteredTodos.isEmpty) {
              return _buildEmptyFilterState(context, state.filter);
            }

            return CustomScrollView(
              slivers: [
                // Header con estadísticas - Responsivo
                SliverToBoxAdapter(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
                      final screenWidth = MediaQuery.of(context).size.width;
                      
                      return Container(
                        margin: EdgeInsets.all(isLandscape ? 12 : 16),
                        padding: EdgeInsets.all(isLandscape ? 12 : 16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.colorScheme.primary.withOpacity(0.1),
                              theme.colorScheme.secondary.withOpacity(0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: theme.colorScheme.primary.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: isLandscape 
                            ? Row(
                                children: [
                                  Expanded(
                                    child: _buildStatCard(
                                      context,
                                      'Total',
                                      '${state.todos.length}',
                                      Icons.list_rounded,
                                      theme.colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildStatCard(
                                      context,
                                      'Activas',
                                      '${state.todos.where((t) => !t.isCompleted).length}',
                                      Icons.radio_button_unchecked_rounded,
                                      Colors.orange.shade600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildStatCard(
                                      context,
                                      'Completadas',
                                      '${state.todos.where((t) => t.isCompleted).length}',
                                      Icons.check_circle_rounded,
                                      Colors.green.shade600,
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(
                                    child: _buildStatCard(
                                      context,
                                      'Total',
                                      '${state.todos.length}',
                                      Icons.list_rounded,
                                      theme.colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildStatCard(
                                      context,
                                      'Activas',
                                      '${state.todos.where((t) => !t.isCompleted).length}',
                                      Icons.radio_button_unchecked_rounded,
                                      Colors.orange.shade600,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildStatCard(
                                      context,
                                      'Completadas',
                                      '${state.todos.where((t) => t.isCompleted).length}',
                                      Icons.check_circle_rounded,
                                      Colors.green.shade600,
                                    ),
                                  ),
                                ],
                              ),
                      );
                    },
                  ),
                ),
                
                // Lista de tareas
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final todo = filteredTodos[index];
                      return TodoListTile(
                        todo: todo,
                        onToggleCompleted: (isCompleted) {
                          context.read<TodosOverviewBloc>().add(
                                TodosOverviewTodoCompletionToggled(
                                  todo: todo,
                                  isCompleted: isCompleted,
                                ),
                              );
                        },
                        onDismissed: (_) {
                          context
                              .read<TodosOverviewBloc>()
                              .add(TodosOverviewTodoDeleted(todo));
                          
                          // Mostrar snackbar con opción de deshacer
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Tarea "${todo.title}" eliminada'),
                              action: SnackBarAction(
                                label: 'Deshacer',
                                onPressed: () {
                                  // TODO: Implementar funcionalidad de deshacer
                                },
                              ),
                            ),
                          );
                        },
                        onTap: () {
                          Navigator.of(context).push(
                            EditTodoPage.route(initialTodo: todo),
                          );
                        },
                      );
                    },
                    childCount: filteredTodos.length,
                  ),
                ),
                
                // Espaciado inferior para el FAB
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: MediaQuery.of(context).orientation == Orientation.landscape ? 60 : 80,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          padding: EdgeInsets.symmetric(
            vertical: isLandscape ? 6 : 8, 
            horizontal: isLandscape ? 8 : 12,
          ),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: isLandscape ? 16 : 20,
                color: color,
              ),
              SizedBox(height: isLandscape ? 2 : 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: isLandscape ? 16 : 18,
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w500,
                    fontSize: isLandscape ? 10 : 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, filter) {
    final theme = Theme.of(context);
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.task_alt,
                size: 64,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '¡Comienza tu productividad!',
              style: theme.textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Crea tu primera tarea tocando el botón + abajo',
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    size: 16,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tip: Desliza para eliminar tareas',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.secondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyFilterState(BuildContext context, filter) {
    final theme = Theme.of(context);
    
    String title;
    String subtitle;
    IconData icon;
    
    if (filter == TodosViewFilter.activeOnly) {
      title = '¡Excelente trabajo!';
      subtitle = 'No tienes tareas pendientes';
      icon = Icons.celebration;
    } else if (filter == TodosViewFilter.completedOnly) {
      title = 'Aún no hay tareas completadas';
      subtitle = 'Completa algunas tareas para verlas aquí';
      icon = Icons.check_circle_outline;
    } else {
      title = 'No hay tareas';
      subtitle = 'Crea una nueva tarea para comenzar';
      icon = Icons.task_alt;
    }
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: theme.textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
