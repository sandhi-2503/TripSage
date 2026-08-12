import 'package:flutter/material.dart';
import '../../models/location_model.dart';
import '../../services/location_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/icon_badge.dart';

class LiveTrackingPage extends StatefulWidget {
  const LiveTrackingPage({super.key});

  @override
  State<LiveTrackingPage> createState() => _LiveTrackingPageState();
}

class _LiveTrackingPageState extends State<LiveTrackingPage> {
  final LocationService _locationService = LocationService();
  bool _isTracking = false;
  LocationModel? _latest;

  Future<void> _toggleTracking() async {
    if (_isTracking) {
      await _locationService.stopLiveTracking();
      setState(() => _isTracking = false);
    } else {
      await _locationService.startLiveTracking(
        onUpdate: (loc) {
          if (mounted) setState(() => _latest = loc);
        },
      );
      setState(() => _isTracking = true);
    }
  }

  @override
  void dispose() {
    _locationService.stopLiveTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Live GPS Tracking',
            style: TextStyle(color: AppColors.textPrimary)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: StreamBuilder<LocationModel?>(
        stream: _locationService.watchSavedLocation(),
        initialData: _latest,
        builder: (context, snapshot) {
          final loc = snapshot.data;
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const IconBadge(
                              icon: Icons.location_on, color: AppColors.blue),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isTracking ? 'Tracking Active' : 'Tracking Off',
                                  style: TextStyle(
                                    color: _isTracking
                                        ? AppColors.green
                                        : AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  loc?.address ?? 'No location yet',
                                  style: const TextStyle(
                                      color: AppColors.textSecondary, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (loc != null) ...[
                        const SizedBox(height: 12),
                        Text(loc.timeAgoLabel,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 11)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _toggleTracking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isTracking ? AppColors.red : AppColors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape:
                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: Icon(_isTracking ? Icons.stop : Icons.play_arrow),
                  label: Text(_isTracking ? 'Stop Sharing Location' : 'Start Sharing Location'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'While active, your live location updates automatically and is '
                  'visible to your emergency contacts.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
