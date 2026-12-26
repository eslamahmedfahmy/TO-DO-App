import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/l10n/app_localizations.dart';
import 'package:todo_app/providers/app_config_provider.dart';
import 'package:todo_app/providers/list_provider.dart';
import 'package:todo_app/tabs/taks_list/tasks_list.dart';

class _TasksProvider extends ListsProvider {
  int fetches = 0;
  bool shouldFail = false;

  @override
  Future<void> getAllTasks() async {
    fetches++;
    await Future<void>.value();
    if (shouldFail) throw StateError('Offline');
    notifyListeners();
  }
}

void main() {
  Future<void> showTasks(WidgetTester tester, _TasksProvider tasks) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppConfigProvider()),
        ChangeNotifierProvider<ListsProvider>.value(value: tasks),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: TasksTab()),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('an empty task list does not trigger repeated backend reads',
      (tester) async {
    final tasks = _TasksProvider();
    addTearDown(tasks.dispose);
    await showTasks(tester, tasks);

    expect(find.text('No tasks for this date'), findsOneWidget);
    expect(tasks.fetches, 1);
  });

  testWidgets('a failed task read offers a retry', (tester) async {
    final tasks = _TasksProvider()..shouldFail = true;
    addTearDown(tasks.dispose);
    await showTasks(tester, tasks);
    final retry = find.text('Could not load tasks. Tap to retry.');
    expect(retry, findsOneWidget);

    tasks.shouldFail = false;
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(find.text('No tasks for this date'), findsOneWidget);
    expect(tasks.fetches, 2);
  });
}
