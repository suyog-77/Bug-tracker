import 'package:bug_tracker/models/bug.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Bug is saved and loaded with the same values', () {
    final bug = Bug(
      title: 'Login button not working',
      severity: 'High',
      status: 'In Progress',
      steps: '1. Open app\n2. Tap Login',
    );

    final loaded = Bug.fromMap(bug.toMap());

    expect(loaded.title, 'Login button not working');
    expect(loaded.severity, 'High');
    expect(loaded.status, 'In Progress');
  });

  test('Old saved bugs without a status are still readable', () {
    final loaded = Bug.fromMap({
      'title': 'Old bug',
      'severity': 'Low',
      'isFixed': true,
    });

    expect(loaded.status, 'Fixed');
  });
}
