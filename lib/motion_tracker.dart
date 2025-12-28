import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class MotionTracker extends StatefulWidget {
  const MotionTracker({super.key});

  @override
  State<MotionTracker> createState() => _MotionTrackerState();
}

class _MotionTrackerState extends State<MotionTracker> {
  int _shakeCount = 0;
  static const double _shakeThreshold = 15.0;
  DateTime _lastShakeTime = DateTime.now();
  Color _bgColor = Colors.blueGrey;

  StreamSubscription<AccelerometerEvent>? _accelSub;
  double _currentAcceleration = 0;
  bool _sensorReady = false;

  @override
  void initState() {
    super.initState();
    _initSensor();
  }

  void _initSensor() {
    bool receivedData = false;

    // Timeout 3 giây
    Timer(const Duration(seconds: 3), () {
      if (!receivedData && mounted) {
        setState(() {
          _sensorReady = false;
        });
      }
    });

    _accelSub = accelerometerEvents.listen(
          (event) {
        receivedData = true;

        final acc = sqrt(
          event.x * event.x +
              event.y * event.y +
              event.z * event.z,
        );

        final now = DateTime.now();

        if (acc > _shakeThreshold &&
            now.difference(_lastShakeTime).inMilliseconds > 500) {
          _lastShakeTime = now;

          setState(() {
            _shakeCount++;
            _bgColor =
            Colors.primaries[Random().nextInt(Colors.primaries.length)];
          });
        }

        setState(() {
          _currentAcceleration = acc;
          _sensorReady = true;
        });
      },
      onError: (_) {
        if (mounted) {
          setState(() {
            _sensorReady = false;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(title: const Text("Motion Tracker - Shake to Count")),
      body: Center(
        child: !_sensorReady
            ? const Text(
          "Thiết bị không hỗ trợ cảm biến chuyển động",
          style: TextStyle(fontSize: 18),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.vibration, size: 80, color: Colors.white),
            const SizedBox(height: 20),
            Text(
              "SHAKE COUNT: $_shakeCount",
              style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              "Gia tốc hiện tại:\n${_currentAcceleration.toStringAsFixed(2)} m/s²",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
