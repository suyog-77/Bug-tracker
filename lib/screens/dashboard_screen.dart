import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/bug_controller.dart';
import '../models/bug.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<BugController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: Obx(() {
        final total = c.bugs.length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Total bugs: $total',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _StatCard('Open', c.countFor('Open'), Colors.red),
                _StatCard(
                  'In Progress',
                  c.countFor('In Progress'),
                  Colors.orange,
                ),
                _StatCard('Fixed', c.countFor('Fixed'), Colors.green),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Bugs by severity',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (final s in severities)
              _SeverityBar(
                label: s,
                count: c.bugs.where((b) => b.severity == s).length,
                total: total,
              ),
          ],
        );
      }),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.label, this.count, this.color);

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeverityBar extends StatelessWidget {
  const _SeverityBar({
    required this.label,
    required this.count,
    required this.total,
  });

  final String label;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(width: 70, child: Text(label)),
          Expanded(
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : count / total,
              minHeight: 12,
            ),
          ),
          const SizedBox(width: 12),
          Text('$count'),
        ],
      ),
    );
  }
}
