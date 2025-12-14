import 'package:flutter/material.dart';
import 'core/models.dart';
import 'core/repo.dart';

class BloodRequestPage extends StatefulWidget {
  const BloodRequestPage({super.key});

  @override
  State<BloodRequestPage> createState() => _BloodRequestPageState();
}

class _BloodRequestPageState extends State<BloodRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _patientCtrl = TextEditingController();
  final _hospitalCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();

  BloodGroup? _selectedBg;
  DateTime? _selectedDate;

  @override
  void dispose() {
    _patientCtrl.dispose();
    _hospitalCtrl.dispose();
    _cityCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _submitRequest() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedBg == null || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select blood group and date')),
      );
      return;
    }

    final req = BloodRequest(
      id: AppRepo.I.newid(),
      needed: _selectedBg!,
      patientName: _patientCtrl.text.trim(),
      hospital: _hospitalCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      neededOn: _selectedDate!, // correct field name
      contact: _contactCtrl.text.trim(),
    );

    AppRepo.I.addRequest(req);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request submitted')),
    );

    _formKey.currentState!.reset();
    setState(() {
      _selectedBg = null;
      _selectedDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = AppRepo.I.requests();

    return Scaffold(
      appBar: AppBar(title: const Text('Blood Requests')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Form
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _patientCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Patient Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter patient name' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _hospitalCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Hospital',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter hospital' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _cityCtrl,
                    decoration: const InputDecoration(
                      labelText: 'City',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter city' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _contactCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Contact Number',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Enter contact';
                      if (!RegExp(r'^[6-9]\d{9}$').hasMatch(v)) {
                        return 'Enter 10-digit number starting 6–9';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<BloodGroup>(
                    value: _selectedBg,
                    decoration: const InputDecoration(
                      labelText: 'Required Blood Group',
                      border: OutlineInputBorder(),
                    ),
                    items: BloodGroup.values
                        .map((bg) =>
                            DropdownMenuItem(value: bg, child: Text(bgToText(bg))))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedBg = v),
                    validator: (v) => v == null ? 'Select blood group' : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.date_range),
                          label: Text(_selectedDate == null
                              ? 'Select Date'
                              : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: _submitRequest,
                        icon: const Icon(Icons.send),
                        label: const Text('Submit'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('All Requests',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('No requests yet'))
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final r = items[i];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: const Icon(Icons.bloodtype),
                            title:
                                Text('${r.patientName} (${bgToText(r.needed)})'),
                            subtitle: Text(
                                '${r.hospital}, ${r.city}\nNeeded: ${r.neededOn.day}/${r.neededOn.month}/${r.neededOn.year}'),
                            trailing: Text(r.contact),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
