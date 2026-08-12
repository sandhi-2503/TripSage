import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/incident_model.dart';
import '../../services/incident_service.dart';
import '../../services/sos_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/icon_badge.dart';

class EmergencyDashboardPage extends StatefulWidget {
  const EmergencyDashboardPage({super.key});

  @override
  State<EmergencyDashboardPage> createState() => _EmergencyDashboardPageState();
}

class _EmergencyDashboardPageState extends State<EmergencyDashboardPage> {
  final IncidentService _incidentService = IncidentService();
  final SosService _sosService = SosService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Emergency Dashboard',
            style: TextStyle(color: AppColors.textPrimary)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Recent SOS Alerts',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _sosService.watchRecentAlerts(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                      child: CircularProgressIndicator(color: AppColors.teal)),
                );
              }
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No SOS alerts triggered yet.',
                      style: TextStyle(color: AppColors.textSecondary)),
                );
              }
              return Column(
                children: docs.map((doc) {
                  final data = doc.data();
                  final ts = (data['triggeredAt'] as Timestamp?)?.toDate();
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const IconBadge(icon: Icons.sos_rounded, color: AppColors.red),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(data['address'] ?? 'Location unavailable',
                                  style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13)),
                              if (data['contactedName'] != null)
                                Text('Contacted ${data['contactedName']}',
                                    style: const TextStyle(
                                        color: AppColors.textSecondary, fontSize: 12)),
                              if (ts != null)
                                Text(ts.toLocal().toString(),
                                    style: const TextStyle(
                                        color: AppColors.textSecondary, fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 28),
          const Text('Incident Reports',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          StreamBuilder<List<IncidentModel>>(
            stream: _incidentService.watchIncidents(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                      child: CircularProgressIndicator(color: AppColors.teal)),
                );
              }
              final incidents = snapshot.data!;
              final open = incidents.where((i) => i.status == IncidentStatus.open).length;
              final resolved =
                  incidents.where((i) => i.status == IncidentStatus.resolved).length;

              return Row(
                children: [
                  Expanded(
                    child: _summaryTile('Total', '${incidents.length}', AppColors.teal),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: _summaryTile('Open', '$open', AppColors.red)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _summaryTile('Resolved', '$resolved', AppColors.green)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _summaryTile(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}
