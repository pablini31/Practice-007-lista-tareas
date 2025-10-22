import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:javerage_todos/features/edit_todo/view/edit_todo_page.dart';
import 'package:javerage_todos/features/home/cubit/home_cubit.dart';
import 'package:javerage_todos/features/stats/view/stats_page.dart';
import 'package:javerage_todos/features/todos_overview/view/todos_overview_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(),
      child: const HomeView(),
    );
  }
}

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedTab = context.select((HomeCubit cubit) => cubit.state.tab);
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final isLandscape = mediaQuery.orientation == Orientation.landscape;
    final screenWidth = mediaQuery.size.width;

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedTab.index,
          children: const [TodosOverviewPage(), StatsPage()],
        ),
      ),
      floatingActionButtonLocation: isLandscape 
          ? FloatingActionButtonLocation.endFloat
          : FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        margin: EdgeInsets.only(
          bottom: isLandscape ? 8.0 : 4.0,
        ),
        child: FloatingActionButton.extended(
          key: const Key('homeView_addTodo_floatingActionButton'),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).push(EditTodoPage.route());
          },
          icon: Icon(
            Icons.add,
            size: isLandscape ? 20 : 24,
          ),
          label: Text(
            isLandscape || screenWidth < 360 ? 'Nueva' : 'Nueva Tarea',
            style: TextStyle(
              fontSize: isLandscape ? 13 : 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          elevation: 6,
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Container(
            height: isLandscape ? 56.0 : 64.0,
            padding: EdgeInsets.symmetric(
              horizontal: isLandscape ? 16.0 : 12.0,
              vertical: isLandscape ? 4.0 : 6.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: _HomeTabButton(
                    groupValue: selectedTab,
                    value: HomeTab.todos,
                    icon: Icons.list_rounded,
                    label: 'Tareas',
                  ),
                ),
                if (!isLandscape) SizedBox(width: screenWidth * 0.12), // Space for FAB
                Expanded(
                  child: _HomeTabButton(
                    groupValue: selectedTab,
                    value: HomeTab.stats,
                    icon: Icons.analytics_outlined,
                    label: isLandscape ? 'Stats' : 'Estadísticas',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeTabButton extends StatefulWidget {
  const _HomeTabButton({
    required this.groupValue,
    required this.value,
    required this.icon,
    required this.label,
  });

  final HomeTab groupValue;
  final HomeTab value;
  final IconData icon;
  final String label;

  @override
  State<_HomeTabButton> createState() => _HomeTabButtonState();
}

class _HomeTabButtonState extends State<_HomeTabButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSelected = widget.groupValue == widget.value;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final screenWidth = MediaQuery.of(context).size.width;
    
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: (_) => _animationController.forward(),
            onTapUp: (_) => _animationController.reverse(),
            onTapCancel: () => _animationController.reverse(),
            onTap: () {
              HapticFeedback.selectionClick();
              context.read<HomeCubit>().setTab(widget.value);
            },
            child: Container(
              constraints: BoxConstraints(
                maxHeight: isLandscape ? 44.0 : 52.0,
                maxWidth: screenWidth * 0.35,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: isLandscape ? 8 : 12, 
                  vertical: isLandscape ? 4 : 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? theme.colorScheme.primary.withOpacity(0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected 
                        ? theme.colorScheme.primary.withOpacity(0.3)
                        : Colors.transparent,
                    width: 1,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.all(isLandscape ? 4 : 6),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? theme.colorScheme.primary.withOpacity(0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        widget.icon,
                        size: isLandscape ? 18 : 20,
                        color: isSelected 
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                    SizedBox(height: isLandscape ? 2 : 4),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.label,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isSelected 
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface.withOpacity(0.6),
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            fontSize: isLandscape ? 10 : 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
