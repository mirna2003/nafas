import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'flex_models.dart';

/// State shared across the whole Flexibility section.
class FlexibilityController extends ChangeNotifier {
  FlexibilityController(
      {this.activeTask, this.onSessionComplete, this.totalXp = 0});

  FlexTask? activeTask;
  final SessionCompleteCallback? onSessionComplete;
  bool soundOn = true;
  int totalXp;
  bool taskDone = false;
  final List<SessionResult> history = [];

  int get level => 1 + totalXp ~/ 200;
  String get levelTitle {
    const t = ['Breathing Master', 'Flow Seeker', 'Zen Mover'];
    return 'Level $level: ${t[(level - 1).clamp(0, 2)]}';
  }

  /// The task only applies to its own game and until it is completed.
  FlexTask? taskFor(FlexGame g) =>
      (activeTask != null && activeTask!.game == g && !taskDone)
          ? activeTask
          : null;

  void toggleSound() {
    soundOn = !soundOn;
    notifyListeners();
  }

  /// Gentle feedback (haptic always, click sound only if sound is on).
  void tick() {
    HapticFeedback.lightImpact();
    if (soundOn) SystemSound.play(SystemSoundType.click);
  }

  void completeSession(SessionResult r) {
    totalXp += r.xpEarned;
    history.add(r);
    if (activeTask != null && r.taskId == activeTask!.id) taskDone = true;
    onSessionComplete?.call(r);
    notifyListeners();
  }
}
