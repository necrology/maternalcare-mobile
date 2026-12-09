import 'package:flutter/material.dart';

/// Compact patient card for list view / dashboard
class PatientSummaryCard extends StatelessWidget {
  final dynamic patient; // Accepts any patient model type with same fields
  final VoidCallback? onTap;

  const PatientSummaryCard({super.key, this.patient, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          child: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(patient.namaLengkap ?? patient.nama ?? 'Tidak ada nama'),
        subtitle: Text('Umur Kehamilan: ${patient.umurKehamilan} minggu'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Chip(
              label: Text('Aktif', style: TextStyle(fontSize: 11)),
              padding: EdgeInsets.zero,
              labelStyle: TextStyle(color: Colors.green),
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
