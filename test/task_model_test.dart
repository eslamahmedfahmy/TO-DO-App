import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/models/task_model.dart';

void main() {
  test('fromFireStore reads the fields it writes, including the timestamp', () {
    final when = DateTime(2026, 12, 14, 9, 30);
    final task = TaskModel.fromFireStore({
      'id': 'abc',
      'title': 'Buy milk',
      'description': 'Two litres',
      'dateTime': when.millisecondsSinceEpoch,
      'isDone': true,
    });

    expect(task.id, 'abc');
    expect(task.title, 'Buy milk');
    expect(task.description, 'Two litres');
    expect(task.dateTime, when);
    expect(task.isDone, true);
  });

  test('toFireStore writes the same keys fromFireStore reads', () {
    final when = DateTime(2026, 1, 2, 3, 4);
    final task = TaskModel(title: 'Task', description: 'Body', dateTime: when, isDone: true);
    final map = task.toFireStore();

    expect(map['title'], 'Task');
    expect(map['description'], 'Body');
    expect(map['dateTime'], when.millisecondsSinceEpoch);
    expect(map['isDone'], true);

    final roundTrip = TaskModel.fromFireStore(map);
    expect(roundTrip.title, 'Task');
    expect(roundTrip.dateTime, when);
    expect(roundTrip.isDone, true);
  });

  test('a new task starts not done with an empty id', () {
    final task = TaskModel(title: 't', description: 'd', dateTime: DateTime(2026));
    expect(task.id, '');
    expect(task.isDone, false);
    expect(TaskModel.collectionName, 'tasks');
  });
}
