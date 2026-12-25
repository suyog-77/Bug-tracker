const severities = ['Low', 'Medium', 'High'];
const statuses = ['Open', 'In Progress', 'Fixed'];

class Bug {
  Bug({
    this.id = '',
    required this.title,
    required this.severity,
    this.status = 'Open',
    this.description = '',
    this.steps = '',
  });

  final String id; // the Firestore document id
  final String title;
  final String severity;
  final String status;
  final String description;
  final String steps;

  Map<String, dynamic> toMap() => {
    'title': title,
    'severity': severity,
    'status': status,
    'description': description,
    'steps': steps,
  };

  // Also reads bugs saved by the older version of the app
  static Bug fromMap(Map<String, dynamic> map, {String id = ''}) => Bug(
    id: id,
    title: map['title'] ?? '',
    severity: map['severity'] ?? 'Low',
    status: map['status'] ?? (map['isFixed'] == true ? 'Fixed' : 'Open'),
    description: map['description'] ?? '',
    steps: map['steps'] ?? '',
  );
}
