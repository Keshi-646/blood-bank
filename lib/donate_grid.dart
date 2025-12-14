import 'package:flutter/material.dart';
import 'core/models.dart';
import 'core/repo.dart';
import 'package:flutter/services.dart'; // for Clipboard

class griddemo extends StatefulWidget {
  const griddemo({super.key});
  @override
  State<griddemo> createState() => _griddemoState();
}

class _griddemoState extends State<griddemo> {
  BloodGroup? _bg;
  final _cityCtrl = TextEditingController();

  // NEW – eligibility inputs
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _eligForm = GlobalKey<FormState>();
  bool _available = true;

  @override
  void dispose() {
    _cityCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  void _saveEligibility() {
    if (!(_eligForm.currentState?.validate() ?? false)) return;
    final age = int.parse(_ageCtrl.text.trim());
    final wt = double.parse(_weightCtrl.text.trim());

    try {
      AppRepo.I.upsertCurrentUserAsDonor(
        ageYears: age,
        weightKg: wt,
        available: _available,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You are now registered as a donor ✅')),
      );
      setState(() {}); // refresh list
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final donors = AppRepo.I.donors(bg: _bg, city: _cityCtrl.text);

    return Scaffold(
      appBar: AppBar(title: const Text('Donors')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // 🔎 Filters row
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<BloodGroup>(
                    initialValue: _bg,
                    decoration: const InputDecoration(
                      labelText: 'Blood Group',
                      border: OutlineInputBorder(),
                    ),
                    items: BloodGroup.values
                        .map((bg) => DropdownMenuItem(
                              value: bg,
                              child: Text(bgToText(bg)),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _bg = v),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _cityCtrl,
                    decoration: const InputDecoration(
                      labelText: 'City',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 🩸 NEW – Eligibility Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Form(
                  key: _eligForm,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Become a Donor',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _ageCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Age (years)',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Enter age';
                                final n = int.tryParse(v);
                                if (n == null) return 'Enter valid age';
                                if (n < 18 || n > 65) return 'Age 18–65 only';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _weightCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Weight (kg)',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Enter weight';
                                final n = double.tryParse(v);
                                if (n == null) return 'Enter valid weight';
                                if (n < 50) return 'Weight ≥ 50 kg';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        value: _available,
                        onChanged: (v) => setState(() => _available = v),
                        title: const Text('Available to donate'),
                        contentPadding: EdgeInsets.zero,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          onPressed: _saveEligibility,
                          icon: const Icon(Icons.check_circle),
                          label: const Text('Save Eligibility'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // 📋 Donors list
            Expanded(
              child: donors.isEmpty
                  ? const Center(child: Text('No donors found'))
                  : ListView.builder(
                      itemCount: donors.length,
                      itemBuilder: (_, i) {
                        final d = donors[i];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.bloodtype),
                            title: Text('${d.name} — ${bgToText(d.bloodGroup)}'),
                            subtitle: Text([
                              d.city,
                              if (d.ageYears != null) 'Age: ${d.ageYears}',
                              if (d.weightKg != null) 'Wt: ${d.weightKg} kg',
                              if (d.phone != null) 'Phone: ${d.phone}',
                              if (!d.available) 'Not available',
                            ].join(' • ')),
                            trailing: Wrap(
                              spacing: 6,
                              children: [
                                IconButton(
                                  tooltip: 'Copy phone',
                                  icon: const Icon(Icons.copy),
                                  onPressed: d.phone == null
                                      ? null
                                      : () {
                                          Clipboard.setData(
                                              ClipboardData(text: d.phone!));
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                                  content: Text('Phone copied')));
                                        },
                                ),
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.notifications),
                                  label: const Text('Notify'),
                                  onPressed: () {
                                    final reqs = AppRepo.I.requests();
                                    if (reqs.isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content:
                                                Text('No requests to notify')),
                                      );
                                      return;
                                    }
                                    final latest = reqs.first;
                                    AppRepo.I.notifyDonor(d, latest);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              'Notified ${d.name} for ${bgToText(latest.needed)}')),
                                    );
                                  },
                                ),
                              ],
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
