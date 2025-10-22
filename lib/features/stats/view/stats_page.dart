import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:javerage_todos/features/stats/bloc/stats_bloc.dart';
import 'package:javerage_todos/l10n/l10n.dart';
import 'package:todos_repository/todos_repository.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => StatsBloc(
        todosRepository: context.read<TodosRepository>(),
      )..add(const StatsSubscriptionRequested()),
      child: const StatsView(),
    );
  }
}

class StatsView extends StatelessWidget {
  const StatsView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StatsBloc>().state;
    final theme = Theme.of(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    
    final totalTodos = state.completedTodos + state.activeTodos;
    final completionRate = totalTodos > 0 
        ? (state.completedTodos / totalTodos) * 100 
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estadísticas'),
        elevation: 0,
      ),
      body: SafeArea(
        child: totalTodos == 0 
            ? _buildEmptyState(context)
            : CustomScrollView(
                slivers: [
                  // Header con progreso principal
                  SliverToBoxAdapter(
                    child: Container(
                      margin: EdgeInsets.all(isLandscape ? 12.0 : 16.0),
                      padding: EdgeInsets.all(isLandscape ? 16.0 : 24.0),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.secondary,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.analytics_outlined,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Progreso General',
                                      style: theme.textTheme.titleLarge?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${completionRate.toStringAsFixed(1)}% completado',
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: Colors.white.withOpacity(0.9),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${state.completedTodos}/$totalTodos',
                                style: theme.textTheme.headlineLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: completionRate / 100,
                              backgroundColor: Colors.white.withOpacity(0.3),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Tarjetas de estadísticas
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isLandscape ? 12.0 : 16.0,
                    ),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isLandscape ? 4 : 2,
                        childAspectRatio: isLandscape ? 1.0 : 1.1,
                        crossAxisSpacing: isLandscape ? 8 : 12,
                        mainAxisSpacing: isLandscape ? 8 : 12,
                      ),
                      delegate: SliverChildListDelegate([
                        _buildStatCard(
                          context,
                          'Total',
                          '$totalTodos',
                          Icons.list_rounded,
                          theme.colorScheme.primary,
                          'Todas las tareas',
                        ),
                        _buildStatCard(
                          context,
                          'Activas',
                          '${state.activeTodos}',
                          Icons.radio_button_unchecked_rounded,
                          Colors.orange.shade600,
                          'Por completar',
                        ),
                        _buildStatCard(
                          context,
                          'Completadas',
                          '${state.completedTodos}',
                          Icons.check_circle_rounded,
                          Colors.green.shade600,
                          'Finalizadas',
                        ),
                        _buildStatCard(
                          context,
                          'Eficiencia',
                          '${completionRate.toStringAsFixed(0)}%',
                          Icons.trending_up_rounded,
                          theme.colorScheme.secondary,
                          'Completado',
                        ),
                      ]),
                    ),
                  ),
                  
                  // Insights y consejos
                  SliverToBoxAdapter(
                    child: Container(
                      margin: EdgeInsets.all(isLandscape ? 12.0 : 16.0),
                      padding: EdgeInsets.all(isLandscape ? 16.0 : 20.0),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.colorScheme.outline.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline,
                                color: theme.colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Insights',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _getInsightMessage(completionRate, state.activeTodos),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Espaciado inferior para el FAB
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: MediaQuery.of(context).orientation == Orientation.landscape ? 60 : 80,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    String subtitle,
  ) {
    final theme = Theme.of(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    
    return LayoutBuilder(
      builder: (context, constraints) {
        return Card(
          elevation: 2,
          shadowColor: color.withOpacity(0.2),
          margin: EdgeInsets.zero,
          child: Container(
            padding: EdgeInsets.all(isLandscape ? 12 : 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.1),
                  color.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isLandscape ? 6 : 8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        icon,
                        color: color,
                        size: isLandscape ? 16 : 20,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                SizedBox(height: isLandscape ? 8 : 12),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                        fontSize: isLandscape ? 20 : 24,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: isLandscape ? 2 : 4),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: isLandscape ? 12 : 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (!isLandscape) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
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
                Icons.analytics_outlined,
                size: 64,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Sin estadísticas aún',
              style: theme.textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Crea algunas tareas para ver tus estadísticas de productividad',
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
                    Icons.trending_up,
                    size: 16,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Comienza a ser más productivo',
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

  String _getInsightMessage(double completionRate, int activeTodos) {
    if (completionRate >= 80) {
      return '¡Excelente trabajo! Tienes una alta tasa de completado. Sigue así para mantener tu productividad.';
    } else if (completionRate >= 50) {
      return 'Buen progreso. Tienes $activeTodos tareas pendientes. ¡Puedes completar algunas más hoy!';
    } else if (activeTodos > 5) {
      return 'Tienes muchas tareas pendientes. Considera priorizar las más importantes para mejorar tu eficiencia.';
    } else {
      return 'Estás comenzando tu viaje de productividad. Cada tarea completada es un paso hacia tus objetivos.';
    }
  }
}