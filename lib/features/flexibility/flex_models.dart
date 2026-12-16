enum FlexGame { pose, breath }

/// A coach-assigned (or default) task that a mini-game receives as input.
class FlexTask {
  final String id;
  final FlexGame game;
  final String title; // e.g. "10 Breath Cycles", "8 Flexibility Reps"
  final int targetUnits; // reps or breath cycles
  final int xpReward;
  const FlexTask(
      {required this.id,
      required this.game,
      required this.title,
      required this.targetUnits,
      this.xpReward = 50});
}

/// Output of a finished session -> send to profile / backend / coach.
class SessionResult {
  final FlexGame gameType;
  final int completedUnits;
  final int scoreEarned;
  final int xpEarned;
  final String? taskId;
  const SessionResult(
      {required this.gameType,
      required this.completedUnits,
      required this.scoreEarned,
      required this.xpEarned,
      this.taskId});
}

typedef SessionCompleteCallback = void Function(SessionResult result);
