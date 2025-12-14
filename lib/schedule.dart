import 'package:flutter/material.dart';
import 'core/models.dart';
import 'core/repo.dart';

class Scheduledemo extends StatefulWidget {
  @override
  State<Scheduledemo> createState() => _ScheduledemoState();
}

class _ScheduledemoState extends State<Scheduledemo> {
  final TextEditingController _centerCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();

  void _addAppointment() {
    if (_centerCtrl.text.trim().isEmpty) return;

    AppRepo.I.addAppointment(
      Appointment(
        id: AppRepo.I.newid(),
        dateTime: DateTime.now().add(const Duration(days: 1)),
        center: _centerCtrl.text,
        note: _noteCtrl.text,
      ),
    );

    _centerCtrl.clear();
    _noteCtrl.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final appointments = AppRepo.I.appointments();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Schedules'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add New Appointment',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _centerCtrl,
              decoration: const InputDecoration(
                labelText: 'Donation Center',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addAppointment,
                icon: const Icon(Icons.add),
                label: const Text('Add Appointment'),
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const Text(
              'Upcoming Appointments',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: appointments.isEmpty
                  ? const Center(child: Text('No appointments yet'))
                  : ListView.builder(
                      itemCount: appointments.length,
                      itemBuilder: (_, i) {
                        final a = appointments[i];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: const Icon(Icons.schedule),
                            title: Text(a.center),
                            subtitle: Text(
                              'Date: ${a.dateTime.day}/${a.dateTime.month}/${a.dateTime.year}\n'
                              'Note: ${a.note.isEmpty ? '—' : a.note}',
                            ),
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
