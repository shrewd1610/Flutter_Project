import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/request_provider.dart';
import '../widgets/stats_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final requestProvider = Provider.of<RequestProvider>(context);
    final analytics = requestProvider.analytics;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: analytics == null
          ? const Center(child: CircularProgressIndicator())
          : GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        children: [
          StatsCard(
            title: 'Total Requests',
            value: '${analytics.total}',
            icon: Icons.assignment,
            color: Colors.blue,
          ),
          StatsCard(
            title: 'Pending',
            value: '${analytics.pending}',
            icon: Icons.pending,
            color: Colors.orange,
          ),
          StatsCard(
            title: 'In Progress',
            value: '${analytics.inProgress}',
            icon: Icons.build,
            color: Colors.amber,
          ),
          StatsCard(
            title: 'Completed',
            value: '${analytics.completed}',
            icon: Icons.check_circle,
            color: Colors.green,
          ),
          StatsCard(
            title: 'High Priority',
            value: '${analytics.highPriority}',
            icon: Icons.priority_high,
            color: Colors.red,
          ),
        ],
      ),
    );
  }
}
