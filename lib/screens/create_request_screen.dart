import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/request_provider.dart';
import '../models/maintenance_request.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({Key? key}) : super(key: key);

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _description = '';
  RequestPriority? _selectedPriority;
  RequestCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final requestProvider = Provider.of<RequestProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Request')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Title'),
                onSaved: (val) => _title = val ?? '',
                validator: (val) =>
                val == null || val.isEmpty ? 'Enter a title' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Description'),
                onSaved: (val) => _description = val ?? '',
              ),
              DropdownButtonFormField<RequestPriority>(
                decoration: const InputDecoration(labelText: 'Priority'),
                value: _selectedPriority,
                onChanged: (val) => setState(() => _selectedPriority = val),
                items: RequestPriority.values
                    .map((p) => DropdownMenuItem(
                  value: p,
                  child: Text(p.toString().split('.').last),
                ))
                    .toList(),
              ),
              DropdownButtonFormField<RequestCategory>(
                decoration: const InputDecoration(labelText: 'Category'),
                value: _selectedCategory,
                onChanged: (val) => setState(() => _selectedCategory = val),
                items: RequestCategory.values
                    .map((c) => DropdownMenuItem(
                  value: c,
                  child: Text(c.toString().split('.').last),
                ))
                    .toList(),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: requestProvider.isLoading
                    ? null
                    : () async {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    final success =
                    await requestProvider.createRequest({
                      'title': _title,
                      'description': _description,
                      'priority': MaintenanceRequest.priorityToApi(_selectedPriority!),
                      'category': MaintenanceRequest.categoryToApi(_selectedCategory!),
                    });
                    if (success && mounted) {
                      Navigator.pop(context);
                    }
                  }
                },
                child: requestProvider.isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Submit'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
