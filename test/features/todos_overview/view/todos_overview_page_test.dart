import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:javerage_todos/features/todos_overview/bloc/todos_overview_bloc.dart';
import 'package:javerage_todos/features/todos_overview/view/todos_overview_page.dart';
import 'package:javerage_todos/l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:todos_repository/todos_repository.dart';

class MockTodosRepository extends Mock implements TodosRepository {}

class MockTodosOverviewBloc extends Mock implements TodosOverviewBloc {}

void main() {
  group('TodosOverviewPage', () {
    late TodosRepository todosRepository;

    setUp(() {
      todosRepository = MockTodosRepository();
      when(() => todosRepository.getTodos()).thenAnswer((_) => const Stream.empty());
    });

    testWidgets('renders a TodosOverviewView', (tester) async {
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: todosRepository,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const TodosOverviewPage(),
          ),
        ),
      );

      expect(find.byType(TodosOverviewView), findsOneWidget);
    });
  });
}
