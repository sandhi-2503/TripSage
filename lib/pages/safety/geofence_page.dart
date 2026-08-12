import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/location_model.dart';
import '../../services/geofence_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/icon_badge.dart';

class GeofencePage extends StatefulWidget {
  const GeofencePage({super.key});

  @override
  State<GeofencePage> createState() => _GeofencePageState();
}

class _GeofencePageState extends State<GeofencePage> {
  final GeofenceService _service = GeofenceService();

  Future<void> _addZoneAtCurrentLocation() async {
    final nameCtrl = TextEditingController();
    double radius = 500;

    try {
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      await showModalBottomSheet(
        context: context,
        backgroundColor: AppColors.surface,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setSheetState) => Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('New Safe Zone',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Zone name',
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.surfaceLight,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Radius: ${radius.toInt()} m',
                    style: const TextStyle(color: AppColors.textSecondary)),
                Slider(
                  value: radius,
                  min: 100,
                  max: 2000,
                  divisions: 19,
                  activeColor: AppColors.orange,
                  onChanged: (v) => setSheetState(() => radius = v),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape:
                          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty) return;
                      await _service.addZone(GeofenceZoneModel(
                        id: '',
                        name: nameCtrl.text.trim(),
                        latitude: position.latitude,
                        longitude: position.longitude,
                        radiusMeters: radius,
                      ));
                      if (mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Save Safe Zone'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            backgroundColor: AppColors.red,
            content: Text('Could not get current location.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Geo-Fencing', style: TextStyle(color: AppColors.textPrimary)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.orange,
        onPressed: _addZoneAtCurrentLocation,
        child: const Icon(Icons.add_location_alt),
      ),
      body: StreamBuilder<List<GeofenceZoneModel>>(
        stream: _service.watchZones(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.teal));
          }
          final zones = snapshot.data!;
          if (zones.isEmpty) {
            return const Center(
              child: Text('No safe zones set. Tap + to add one at your current location.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: zones.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final z = zones[i];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const IconBadge(icon: Icons.shield_rounded, color: AppColors.orange),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(z.name,
                              style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600)),
                          Text('Radius: ${z.radiusMeters.toInt()} m',
                              style: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                    Switch(
                      value: z.isActive,
                      activeColor: AppColors.orange,
                      onChanged: (v) => _service.setZoneActive(z.id, v),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.red),
                      onPressed: () => _service.deleteZone(z.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
