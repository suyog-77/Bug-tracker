import 'package:bug_tracker/models/bug.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Bug keeps its values when saved and loaded', () {
    final bug = Bug(
      title: 'Login button not working',
      severity: 'High',
      status: 'In Progress',
      description: 'Nothing happens on tap',
      steps: '1. Open app\n2. Tap Login',
    );

    final loaded = Bug.fromMap(bug.toMap(), id: 'abc123');

    expect(loaded.id, 'abc123');
    expect(loaded.title, 'Login button not working');
    expect(loaded.severity, 'High');
    expect(loaded.status, 'In Progress');
    expect(loaded.steps, '1. Open app\n2. Tap Login');
  });

  test('A new bug starts as Open', () {
    final bug = Bug(title: 'Crash on start', severity: 'Low');

    expect(bug.status, 'Open');
  });

  test('Old bugs without a status are still readable', () {
    final loaded = Bug.fromMap({
      'title': 'Old bug',
      'severity': 'Low',
      'isFixed': true,
    });

    expect(loaded.status, 'Fixed');
  });

  test('Missing fields get safe default values', () {
    final loaded = Bug.fromMap({});

    expect(loaded.title, '');
    expect(loaded.severity, 'Low');
    expect(loaded.status, 'Open');
  });
}
