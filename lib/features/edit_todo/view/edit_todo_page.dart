import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:javerage_todos/features/edit_todo/bloc/edit_todo_bloc.dart';
import 'package:javerage_todos/l10n/l10n.dart';
import 'package:todos_repository/todos_repository.dart';

class EditTodoPage extends StatelessWidget {
  const EditTodoPage({super.key});

  static Route<void> route({Todo? initialTodo}) {
    return MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) => BlocProvider(
        create: (context) => EditTodoBloc(
          todosRepository: context.read<TodosRepository>(),
          initialTodo: initialTodo,
        ),
        child: const EditTodoPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EditTodoBloc, EditTodoState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == EditTodoStatus.success,
      listener: (context, state) => Navigator.of(context).pop(),
      child: const EditTodoView(),
    );
  }
}

class EditTodoView extends StatelessWidget {
  const EditTodoView({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select((EditTodoBloc bloc) => bloc.state.status);
    final isNewTodo = context.select(
      (EditTodoBloc bloc) => bloc.state.isNewTodo,
    );
    final theme = Theme.of(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(
          isNewTodo ? 'Nueva Tarea' : 'Editar Tarea',
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (!status.isLoadingOrSuccess)
            TextButton(
              onPressed: () => context.read<EditTodoBloc>().add(const EditTodoSubmitted()),
              child: Text(
                'Guardar',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Indicador de progreso
            if (status.isLoadingOrSuccess)
              LinearProgressIndicator(
                backgroundColor: theme.colorScheme.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.primary,
                ),
              ),
            
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(isLandscape ? 12.0 : 16.0),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 32,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Header con icono - Responsivo
                          Container(
                            padding: EdgeInsets.all(isLandscape ? 16 : 20),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.colorScheme.primary.withOpacity(0.2),
                              ),
                            ),
                            child: isLandscape 
                                ? Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.primary.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Icon(
                                          isNewTodo ? Icons.add_task : Icons.edit_note,
                                          color: theme.colorScheme.primary,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          isNewTodo ? 'Nueva tarea' : 'Editar tarea',
                                          style: theme.textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.primary.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          isNewTodo ? Icons.add_task : Icons.edit_note,
                                          color: theme.colorScheme.primary,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isNewTodo ? 'Crear nueva tarea' : 'Modificar tarea',
                                              style: theme.textTheme.titleLarge?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              isNewTodo 
                                                  ? 'Organiza tu día con una nueva tarea'
                                                  : 'Actualiza los detalles de tu tarea',
                                              style: theme.textTheme.bodyMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                          
                          SizedBox(height: isLandscape ? 16.0 : 24.0),
                          
                          // Campos del formulario
                          const _TitleField(),
                          SizedBox(height: isLandscape ? 12.0 : 16.0),
                          const _DescriptionField(),
                          
                          SizedBox(height: isLandscape ? 16.0 : 24.0),
                          
                          // Consejos - Solo en portrait o pantallas grandes
                          if (!isLandscape || MediaQuery.of(context).size.width > 600)
                            Container(
                              padding: EdgeInsets.all(isLandscape ? 12 : 16),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: theme.colorScheme.secondary.withOpacity(0.2),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.lightbulb_outline,
                                    color: theme.colorScheme.secondary,
                                    size: isLandscape ? 18 : 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Tip: Sé específico en el título y agrega detalles en la descripción.',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.secondary,
                                        fontSize: isLandscape ? 11 : 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          
                          // Espaciado para el FAB
                          SizedBox(height: isLandscape ? 60 : 80),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: status.isLoadingOrSuccess 
          ? null 
          : Container(
              margin: EdgeInsets.only(
                bottom: isLandscape ? 8.0 : 16.0,
                right: isLandscape ? 16.0 : 0.0,
              ),
              child: FloatingActionButton.extended(
                onPressed: () => context.read<EditTodoBloc>().add(const EditTodoSubmitted()),
                icon: Icon(
                  Icons.save,
                  size: isLandscape ? 20 : 24,
                ),
                label: Text(
                  isNewTodo ? 'Crear Tarea' : 'Guardar Cambios',
                  style: TextStyle(
                    fontSize: isLandscape ? 13 : 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
    );
  }
}

class _TitleField extends StatelessWidget {
  const _TitleField();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EditTodoBloc>().state;
    final theme = Theme.of(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.title,
                  size: isLandscape ? 18 : 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Título de la tarea',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: isLandscape ? 14 : 16,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '*',
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: isLandscape ? 6 : 8),
            TextFormField(
              key: const Key('editTodoView_title_textFormField'),
              initialValue: state.title,
              enabled: !state.status.isLoadingOrSuccess,
              decoration: InputDecoration(
                hintText: isLandscape 
                    ? 'Ej: Comprar víveres...'
                    : 'Ej: Comprar víveres, Llamar al doctor...',
                prefixIcon: Icon(
                  Icons.task_alt,
                  color: theme.colorScheme.primary.withOpacity(0.7),
                  size: isLandscape ? 20 : 24,
                ),
                counterText: '${state.title.length}/50',
                counterStyle: theme.textTheme.bodySmall?.copyWith(
                  fontSize: isLandscape ? 10 : 12,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: isLandscape ? 12 : 16,
                ),
              ),
              maxLength: 50,
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(
                fontSize: isLandscape ? 14 : 16,
              ),
              inputFormatters: [
                LengthLimitingTextInputFormatter(50),
              ],
              onChanged: (value) {
                context.read<EditTodoBloc>().add(EditTodoTitleChanged(value));
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El título es requerido';
                }
                return null;
              },
            ),
          ],
        );
      },
    );
  }
}

class _DescriptionField extends StatelessWidget {
  const _DescriptionField();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EditTodoBloc>().state;
    final theme = Theme.of(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.description,
                  size: isLandscape ? 18 : 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Descripción (opcional)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: isLandscape ? 14 : 16,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: isLandscape ? 6 : 8),
            TextFormField(
              key: const Key('editTodoView_description_textFormField'),
              initialValue: state.description,
              enabled: !state.status.isLoadingOrSuccess,
              decoration: InputDecoration(
                hintText: isLandscape 
                    ? 'Detalles adicionales...'
                    : 'Agrega detalles adicionales sobre tu tarea...',
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: isLandscape ? 40 : 60),
                  child: Icon(
                    Icons.notes,
                    color: theme.colorScheme.primary.withOpacity(0.7),
                    size: isLandscape ? 20 : 24,
                  ),
                ),
                alignLabelWithHint: true,
                counterText: '${state.description.length}/300',
                counterStyle: theme.textTheme.bodySmall?.copyWith(
                  fontSize: isLandscape ? 10 : 12,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: isLandscape ? 12 : 16,
                ),
              ),
              maxLength: 300,
              minLines: isLandscape ? 2 : 3,
              maxLines: isLandscape ? 4 : 6,
              textAlignVertical: TextAlignVertical.top,
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(
                fontSize: isLandscape ? 14 : 16,
              ),
              inputFormatters: [
                LengthLimitingTextInputFormatter(300),
              ],
              onChanged: (value) {
                context.read<EditTodoBloc>().add(EditTodoDescriptionChanged(value));
              },
            ),
          ],
        );
      },
    );
  }
}