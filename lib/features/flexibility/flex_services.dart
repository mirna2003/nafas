import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';

// ======================= POSE (camera) =======================
enum PoseStatus { off, searching, detected }

/// Plug a real implementation (camera + ML Kit / MediaPipe) here.
/// If permission is denied or the camera is unavailable, set status = off:
/// the game falls back to Tap / Rhythm mode and is never blocked.
abstract class PoseDetectionService {
  ValueListenable<PoseStatus> get status;
  Future<void> start();
  void setEnabled(bool on);
  void dispose();
}

class SimulatedPoseService implements PoseDetectionService {
  final _s = ValueNotifier<PoseStatus>(PoseStatus.searching);
  Timer? _t;
  bool _enabled = true;
  @override
  ValueListenable<PoseStatus> get status => _s;
  @override
  Future<void> start() async {
    _t?.cancel();
    if (!_enabled) {
      _s.value = PoseStatus.off;
      return;
    }
    _s.value = PoseStatus.searching;
    _t = Timer(const Duration(milliseconds: 1500),
        () => _s.value = PoseStatus.detected);
  }

  @override
  void setEnabled(bool on) {
    _enabled = on;
    start();
  }

  @override
  void dispose() {
    _t?.cancel();
    _s.dispose();
  }
}

// ======================= BREATH (microphone) =======================
enum BreathPhase { inhale, hold, exhale }

/// Plug a real microphone analyzer here: expose amplitude 0..1 in [level],
/// and set [micAvailable] = false if permission is denied.
abstract class BreathDetector {
  ValueListenable<double> get level;
  ValueListenable<bool> get micAvailable;
  Future<void> start();
  void setPhase(
      BreathPhase p); // hint from the game (used by the simulator only)
  void dispose();
}

class SimulatedBreathDetector implements BreathDetector {
  final _level = ValueNotifier<double>(0);
  final _mic = ValueNotifier<bool>(true);
  final _r = math.Random();
  Timer? _t;
  BreathPhase _phase = BreathPhase.hold;
  bool simulateGood = true; // demo control: good breath vs missed breath

  @override
  ValueListenable<double> get level => _level;
  @override
  ValueListenable<bool> get micAvailable => _mic;
  void setMic(bool on) => _mic.value = on;
  @override
  void setPhase(BreathPhase p) => _phase = p;

  @override
  Future<void> start() async {
    _t?.cancel();
    _t = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!_mic.value) {
        _level.value = 0;
        return;
      }
      final active = simulateGood && _phase != BreathPhase.hold;
      _level.value =
          active ? .35 + _r.nextDouble() * .5 : _r.nextDouble() * .06;
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _level.dispose();
    _mic.dispose();
  }
}
