import 'package:date_picker_timeline/date_picker_timeline.dart';
// date_picker_timeline is still built against Flutter's legacy Material.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy show Material;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:todo_app/l10n/app_localizations.dart';
import 'package:todo_app/my_theme.dart';
import 'package:todo_app/providers/app_config_provider.dart';
import 'package:todo_app/providers/list_provider.dart';
import 'package:todo_app/screens/edit_task/edit_task_screen.dart';
import 'package:todo_app/tabs/taks_list/task_widget.dart';

class TasksTab extends StatefulWidget {
  const TasksTab({super.key});

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  late Future<void> _taskLoad;

  @override
  void initState() {
    super.initState();
    _taskLoad = context.read<ListsProvider>().getAllTasks();
  }

  void _reloadTasks() {
    setState(() {
      _taskLoad = context.read<ListsProvider>().getAllTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final appConfig = context.watch<AppConfigProvider>();
    final listProvider = context.watch<ListsProvider>();
    final strings = AppLocalizations.of(context)!;

    return Column(
      children: [
        // DatePicker uses Flutter's legacy InkWell and needs its matching Material.
        legacy.Material(
          color: MyTheme.primaryColor,
          child: DatePicker(
            DateTime.now().subtract(const Duration(days: 2)),
            onDateChange: (date) {
              listProvider.setNewSelectedDate(date);
              _reloadTasks();
            },
            daysCount: 365,
            locale: appConfig.appLanguage,
            selectedTextColor: const Color(0xff141922),
            initialSelectedDate: DateTime.now(),
            selectionColor: Colors.white,
            height: MediaQuery.of(context).size.height * 0.15,
          ),
        ),
        const SizedBox(
          height: 16,
        ),
        Expanded(
          child: FutureBuilder<void>(
            future: _taskLoad,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: _reloadTasks,
                    child: Text(strings.retry_loading_tasks),
                  ),
                );
              }
              if (listProvider.tasksList.isEmpty) {
                return Center(child: Text(strings.no_tasks));
              }
              return ListView.builder(
                itemCount: listProvider.tasksList.length,
                itemBuilder: (context, index) {
                  final task = listProvider.tasksList[index];
                  return InkWell(
                    onTap: () => Navigator.pushNamed(
                      context,
                      EditTaskScreen.routeName,
                      arguments: task,
                    ),
                    child: TaskWidget(task: task),
                  );
                },
              );
            },
          ),
        )
      ],
    );
  }
}
