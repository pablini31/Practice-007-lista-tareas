import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:javerage_todos/features/todos_overview/bloc/todos_overview_bloc.dart';
import 'package:javerage_todos/features/todos_overview/models/models.dart';

class TodosOverviewFilterButton extends StatefulWidget {
  const TodosOverviewFilterButton({super.key});

  @override
  State<TodosOverviewFilterButton> createState() => _TodosOverviewFilterButtonState();
}

class _TodosOverviewFilterButtonState extends State<TodosOverviewFilterButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  String _getFilterLabel(TodosViewFilter filter) {
    switch (filter) {
      case TodosViewFilter.all:
        return 'Todas';
      case TodosViewFilter.activeOnly:
        return 'Activas';
      case TodosViewFilter.completedOnly:
        return 'Completadas';
    }
  }

  IconData _getFilterIcon(TodosViewFilter filter) {
    switch (filter) {
      case TodosViewFilter.all:
        return Icons.list_rounded;
      case TodosViewFilter.activeOnly:
        return Icons.radio_button_unchecked_rounded;
      case TodosViewFilter.completedOnly:
        return Icons.check_circle_rounded;
    }
  }

  Color _getFilterColor(TodosViewFilter filter, ThemeData theme) {
    switch (filter) {
      case TodosViewFilter.all:
        return theme.colorScheme.primary;
      case TodosViewFilter.activeOnly:
        return Colors.orange.shade600;
      case TodosViewFilter.completedOnly:
        return Colors.green.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeFilter = context.select(
      (TodosOverviewBloc bloc) => bloc.state.filter,
    );

    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: PopupMenuButton<TodosViewFilter>(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 8,
        shadowColor: theme.colorScheme.primary.withOpacity(0.2),
        tooltip: 'Filtrar tareas',
        onOpened: () {
          HapticFeedback.lightImpact();
          _animationController.forward();
        },
        onCanceled: () {
          _animationController.reverse();
        },
        onSelected: (filter) {
          HapticFeedback.selectionClick();
          _animationController.reverse();
          context.read<TodosOverviewBloc>().add(
            TodosOverviewFilterChanged(filter),
          );
        },
        itemBuilder: (context) {
          return TodosViewFilter.values.map((filter) {
            final isActive = activeFilter == filter;
            final filterColor = _getFilterColor(filter, theme);
            
            return PopupMenuItem(
              value: filter,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                decoration: BoxDecoration(
                  color: isActive 
                      ? filterColor.withOpacity(0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isActive 
                            ? filterColor.withOpacity(0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        _getFilterIcon(filter),
                        size: 18,
                        color: isActive ? filterColor : theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getFilterLabel(filter),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: isActive ? filterColor : theme.colorScheme.onSurface,
                          fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (isActive) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: filterColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList();
        },
        child: AnimatedBuilder(
          animation: _rotationAnimation,
          builder: (context, child) {
            return Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.primary.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getFilterIcon(activeFilter),
                    size: 18,
                    color: _getFilterColor(activeFilter, theme),
                  ),
                  const SizedBox(width: 6),
                  Transform.rotate(
                    angle: _rotationAnimation.value * 3.14159,
                    child: Icon(
                      Icons.expand_more,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}