import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/sos_service.dart';
import '../../theme/app_colors.dart';

class EmergencySOSPage extends StatefulWidget {
  const EmergencySOSPage({super.key});

  @override
  State<EmergencySOSPage> createState() => _EmergencySOSPageState();
}

class _EmergencySOSPageState extends State<EmergencySOSPage> {
  final SosService _sosService = SosService();
  bool _sending = false;
  double _holdProgress = 0;
  Timer? _holdTimer;

  static const _holdDuration = Duration(seconds: 3);
  static const _holdTick = Duration(milliseconds: 50);

  void _startHold() {
    _holdTimer?.cancel();
    setState(() => _holdProgress = 0);
    final totalTicks = _holdDuration.inMilliseconds / _holdTick.inMilliseconds;
    var ticks = 0;
    _holdTimer = Timer.periodic(_holdTick, (timer) async {
      ticks++;
      setState(() => _holdProgress = ticks / totalTicks);
      if (ticks >= totalTicks) {
        timer.cancel();
        await _send();
      }
    });
  }

  void _cancelHold() {
    _holdTimer?.cancel();
    setState(() => _holdProgress = 0);
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final status = await _sosService.triggerSos();
    setState(() {
      _sending = false;
      _holdProgress = 0;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: status == SosStatus.sent ? AppColors.green : AppColors.red,
        content: Text(status == SosStatus.sent
            ? 'SOS sent with your live location'
            : 'Could not send SOS. Check permissions and try again.'),
      ),
    );
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title:
            const Text('Emergency SOS', style: TextStyle(color: AppColors.textPrimary)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onLongPressStart: (_) => _startHold(),
              onLongPressEnd: (_) => _cancelHold(),
              onLongPressCancel: _cancelHold,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 180,
                    height: 180,
                    child: CircularProgressIndicator(
                      value: _holdProgress == 0 ? null : _holdProgress,
                      strokeWidth: 6,
                      color: AppColors.red,
                      backgroundColor: AppColors.surface,
                    ),
                  ),
                  Container(
                    width: 150,
                    height: 150,
                    decoration: const BoxDecoration(
                      color: AppColors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: _sending
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('SOS',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Press and hold for 3 seconds',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'This will call your primary emergency contact and share your live location.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
