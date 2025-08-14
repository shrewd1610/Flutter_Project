import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/request_provider.dart';
import '../models/maintenance_request.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({Key? key}) : super(key: key);

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final requestProvider = Provider.of<RequestProvider>(context);

    final filteredRequests = _selectedFilter == 'All'
        ? requestProvider.requests
        : requestProvider.requests.where((r) =>
    MaintenanceRequest.statusToApi(r.status) == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Requests'),
        actions: [
          DropdownButton<String>(
            value: _selectedFilter,
            onChanged: (val) => setState(() => _selectedFilter = val ?? 'All'),
            items: ['All', 'OPEN', 'IN_PROGRESS', 'COMPLETED']
                .map((status) =>
                DropdownMenuItem(value: status, child: Text(status)))
                .toList(),
          ),
        ],
      ),
      body: requestProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: filteredRequests.length,
        itemBuilder: (context, index) {
          final req = filteredRequests[index];
          return ListTile(
            title: Text(req.title),
            subtitle: Text(req.description ?? ''),
            trailing: Text(MaintenanceRequest.statusToApi(req.status)),
          );
        },
      ),
    );
  }
}
