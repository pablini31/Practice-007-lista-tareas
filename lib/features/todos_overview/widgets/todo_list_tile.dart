import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:todos_repository/todos_repository.dart';

class TodoListTile extends StatefulWidget {
  const TodoListTile({
    required this.todo,
    super.key,
    this.onToggleCompleted,
    this.onDismissed,
    this.onTap,
  });

  final Todo todo;
  final ValueChanged<bool>? onToggleCompleted;
  final DismissDirectionCallback? onDismissed;
  final VoidCallback? onTap;

  @override
  State<TodoListTile> createState() => _TodoListTileState();
}

class _TodoListTileState extends State<TodoListTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _checkAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _checkAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _animationController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }

  void _handleCheckboxChanged(bool? value) {
    if (value != null && widget.onToggleCompleted != null) {
      // Haptic feedback para mejor UX
      HapticFeedback.lightImpact();
      
      // Animación del checkbox
      _animationController.forward().then((_) {
        _animationController.reverse();
      });
      
      widget.onToggleCompleted!(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSize = MediaQuery.of(context).size;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final isSmallScreen = screenSize.width < 360;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            margin: EdgeInsets.symmetric(
              horizontal: isLandscape ? 12 : 16,
              vertical: isLandscape ? 3 : 4,
            ),
            constraints: BoxConstraints(
              minHeight: isLandscape ? 60 : 72,
              maxHeight: isLandscape ? 80 : 120,
            ),
            child: Dismissible(
              key: Key('todoListTile_dismissible_${widget.todo.id}'),
              onDismissed: widget.onDismissed,
              direction: DismissDirection.endToStart,
              background: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      Colors.red.shade400,
                      Colors.red.shade600,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                alignment: Alignment.centerRight,
                padding: EdgeInsets.symmetric(
                  horizontal: isLandscape ? 16 : 20,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                      size: isLandscape ? 20 : 24,
                    ),
                    if (!isLandscape) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Eliminar',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              child: Card(
                elevation: _isPressed ? 8 : 2,
                shadowColor: theme.colorScheme.primary.withOpacity(0.1),
                margin: EdgeInsets.zero,
                child: InkWell(
                  onTapDown: _onTapDown,
                  onTapUp: _onTapUp,
                  onTapCancel: _onTapCancel,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    widget.onTap?.call();
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: EdgeInsets.all(isLandscape ? 12 : 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: widget.todo.isCompleted
                            ? theme.colorScheme.primary.withOpacity(0.3)
                            : Colors.transparent,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Checkbox personalizado con animación
                        GestureDetector(
                          onTap: () => _handleCheckboxChanged(!widget.todo.isCompleted),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: isLandscape ? 20 : 24,
                            height: isLandscape ? 20 : 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: widget.todo.isCompleted
                                  ? theme.colorScheme.primary
                                  : Colors.transparent,
                              border: Border.all(
                                color: widget.todo.isCompleted
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.outline,
                                width: 2,
                              ),
                            ),
                            child: widget.todo.isCompleted
                                ? Icon(
                                    Icons.check,
                                    size: isLandscape ? 12 : 16,
                                    color: theme.colorScheme.onPrimary,
                                  )
                                : null,
                          ),
                        ),
                        
                        SizedBox(width: isLandscape ? 12 : 16),
                        
                        // Contenido de la tarea - Flexible para evitar overflow
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Título
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: (theme.textTheme.titleMedium ?? const TextStyle()).copyWith(
                                  fontSize: isLandscape ? 14 : 16,
                                  decoration: widget.todo.isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                  color: widget.todo.isCompleted
                                      ? theme.textTheme.bodySmall?.color
                                      : theme.textTheme.titleMedium?.color,
                                  fontWeight: widget.todo.isCompleted
                                      ? FontWeight.w400
                                      : FontWeight.w500,
                                ),
                                child: Text(
                                  widget.todo.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  softWrap: false,
                                ),
                              ),
                              
                              // Descripción (si existe y hay espacio)
                              if (widget.todo.description.isNotEmpty && !isLandscape) ...[
                                const SizedBox(height: 4),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  style: (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(
                                    fontSize: 13,
                                    color: widget.todo.isCompleted
                                        ? theme.textTheme.bodySmall?.color
                                        : theme.textTheme.bodyMedium?.color,
                                  ),
                                  child: Text(
                                    widget.todo.description,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: false,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        
                        // Indicador de edición
                        if (widget.onTap != null) ...[
                          SizedBox(width: isLandscape ? 6 : 8),
                          Container(
                            padding: EdgeInsets.all(isLandscape ? 6 : 8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.edit_outlined,
                              size: isLandscape ? 14 : 16,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}