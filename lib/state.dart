// import 'package:flutter/material.dart';

// class Task {
//   final String title;
//   bool done;
//   Task(this.title, {this.done = false});
// }

// class Patient {
//   String name;
//   int age;
//   String diagnosis;
//   String risk; // Low | Medium | High
//   List<int> moods;
//   List<Task> tasks;
//   List<String> games;
//   List<String> notes;
//   Patient(this.name, this.age, this.diagnosis, this.risk, this.moods,
//       {List<Task>? tasks, List<String>? games, List<String>? notes})
//       : tasks = tasks ?? [],
//         games = games ?? [],
//         notes = notes ?? [];
// }

// class GameInfo {
//   final String name, emoji, why;
//   final Color color;
//   const GameInfo(this.name, this.emoji, this.why, this.color);
// }

// const games = [
//   GameInfo('Cat Café', '🐱', 'Calm, cozy and great for anxious cat lovers.', Color(0xFFFFB38A)),
//   GameInfo('Garden Organizer', '🪴', 'Sorting plants helps quiet racing thoughts.', Color(0xFF8FD694)),
//   GameInfo('Cozy Kitchen', '🍲', 'Small repeatable steps give a sense of control.', Color(0xFFFFD36E)),
//   GameInfo('Story Quest', '📖', 'Your venting becomes a character and a quest.', Color(0xFFB69CFF)),
//   GameInfo('Space Journey', '🚀', 'Breathing-paced flight for adventurous minds.', Color(0xFF7FA8FF)),
//   GameInfo('Deep-Sea Dive', '🌊', 'Slow dives paced to your breath.', Color(0xFF58C7D8)),
//   GameInfo('Boxing', '🥊', 'A safe outlet for anger and tension.', Color(0xFFFF8A8A)),
//   GameInfo('Racing', '🏎️', 'Quick focus bursts to lift low energy.', Color(0xFFFF9FD0)),
// ];

// GameInfo suggestGame(int mood) {
//   if (mood <= 3) return games[0];
//   if (mood <= 5) return games[1];
//   if (mood <= 7) return games[4];
//   return games[5];
// }

// class AppState extends ChangeNotifier {
//   String role = 'Patient';
//   String userName = 'Sara';
//   bool crisisAlert = false;

//   final List<Patient> patients = [
//     Patient('Sara', 24, 'Generalized anxiety', 'Medium', [5, 4, 4, 6, 5, 3, 5],
//         tasks: [Task('Brain-dump notebook (10 min)'), Task('Breathing exercise')],
//         games: ['Cat Café', 'Garden Organizer'],
//         notes: ['Responds well to structured tasks.']),
//     Patient('Omar', 29, 'Depression', 'High', [3, 2, 3, 2, 2, 3, 1],
//         tasks: [Task('Gratitude list', done: true)],
//         games: ['Story Quest'],
//         notes: ['Sleep disturbed. Monitor closely.']),
//     Patient('Nour', 21, 'Social anxiety', 'Low', [6, 6, 7, 7, 6, 8, 7],
//         tasks: [Task('Exposure ladder step 2')], games: ['Space Journey']),
//     Patient('Youssef', 34, 'Anger management', 'Medium', [4, 5, 3, 4, 6, 5, 5],
//         tasks: [Task('Anger diary')], games: ['Boxing', 'Story Quest']),
//   ];

//   Patient get me => patients.first;

//   void signIn(String r, String name) {
//     role = r;
//     if (name.trim().isNotEmpty) userName = name.trim();
//     if (r == 'Patient') me.name = userName;
//     notifyListeners();
//   }

//   void logMood(int v) {
//     me.moods.add(v);
//     notifyListeners();
//   }

//   void toggleTask(Task t) {
//     t.done = !t.done;
//     notifyListeners();
//   }

//   void assignTask(Patient p, String title) {
//     p.tasks.add(Task(title));
//     notifyListeners();
//   }

//   void addNote(Patient p, String n) {
//     p.notes.add(n);
//     notifyListeners();
//   }

//   void playedGame(String g) {
//     me.games.add(g);
//     notifyListeners();
//   }

//   void raiseCrisis() {
//     crisisAlert = true;
//     me.risk = 'High';
//     notifyListeners();
//   }

//   void clearCrisis() {
//     crisisAlert = false;
//     notifyListeners();
//   }
// }

// final appState = AppState();

import 'package:flutter/material.dart';

class Task {
  final String title;
  bool done;
  Task(this.title, {this.done = false});
}

class Patient {
  String name;
  int age;
  String diagnosis;
  String risk; // Low | Medium | High
  List<int> moods;
  List<Task> tasks;
  List<String> games;
  List<String> notes;
  Patient(this.name, this.age, this.diagnosis, this.risk, this.moods,
      {List<Task>? tasks, List<String>? games, List<String>? notes})
      : tasks = tasks ?? [],
        games = games ?? [],
        notes = notes ?? [];
}

class GameInfo {
  final String name, emoji, why;
  final Color color;
  final bool isFlexPose;
  const GameInfo(
    this.name,
    this.emoji,
    this.why,
    this.color, {
    this.isFlexPose = false,
  });
}

const games = [
  GameInfo('Cat Café', '🐱', 'Calm, cozy and great for anxious cat lovers.',
      Color(0xFFFFB38A)),
  GameInfo('Garden Organizer', '🪴',
      'Sorting plants helps quiet racing thoughts.', Color(0xFF8FD694)),
  GameInfo('Cozy Kitchen', '🍲',
      'Small repeatable steps give a sense of control.', Color(0xFFFFD36E)),
  GameInfo('Story Quest', '📖', 'Your venting becomes a character and a quest.',
      Color(0xFFB69CFF)),
  GameInfo('Space Journey', '🚀',
      'Breathing-paced flight for adventurous minds.', Color(0xFF7FA8FF)),
  GameInfo('Deep-Sea Dive', '🌊', 'Slow dives paced to your breath.',
      Color(0xFF58C7D8)),
  GameInfo('Boxing', '🥊', 'A safe outlet for anger and tension.',
      Color(0xFFFF8A8A)),
  GameInfo('Racing', '🏎️', 'Quick focus bursts to lift low energy.',
      Color(0xFFFF9FD0)),
  GameInfo(
    'Pose & Flow',
    '🧘',
    'Gentle movement and breath rhythm to release body tension.',
    Color(0xFFF6C560),
    isFlexPose: true,
  ),
];

GameInfo suggestGame(int mood) {
  if (mood <= 3) return games[0];
  if (mood <= 5) return games[1];
  if (mood <= 7) return games[4];
  return games[5];
}

class AppState extends ChangeNotifier {
  String role = 'Patient';
  String userName = 'Sara';
  bool crisisAlert = false;

  final List<Patient> patients = [
    Patient('Sara', 24, 'Generalized anxiety', 'Medium', [
      5,
      4,
      4,
      6,
      5,
      3,
      5
    ], tasks: [
      Task('Brain-dump notebook (10 min)'),
      Task('Breathing exercise')
    ], games: [
      'Cat Café',
      'Garden Organizer'
    ], notes: [
      'Responds well to structured tasks.'
    ]),
    Patient('Omar', 29, 'Depression', 'High', [3, 2, 3, 2, 2, 3, 1],
        tasks: [Task('Gratitude list', done: true)],
        games: ['Story Quest'],
        notes: ['Sleep disturbed. Monitor closely.']),
    Patient('Nour', 21, 'Social anxiety', 'Low', [6, 6, 7, 7, 6, 8, 7],
        tasks: [Task('Exposure ladder step 2')], games: ['Space Journey']),
    Patient('Youssef', 34, 'Anger management', 'Medium', [4, 5, 3, 4, 6, 5, 5],
        tasks: [Task('Anger diary')], games: ['Boxing', 'Story Quest']),
  ];

  Patient get me => patients.first;

  void signIn(String r, String name) {
    role = r;
    if (name.trim().isNotEmpty) userName = name.trim();
    if (r == 'Patient') me.name = userName;
    notifyListeners();
  }

  void logMood(int v) {
    me.moods.add(v);
    notifyListeners();
  }

  void toggleTask(Task t) {
    t.done = !t.done;
    notifyListeners();
  }

  void assignTask(Patient p, String title) {
    p.tasks.add(Task(title));
    notifyListeners();
  }

  void addNote(Patient p, String n) {
    p.notes.add(n);
    notifyListeners();
  }

  void playedGame(String g) {
    me.games.add(g);
    notifyListeners();
  }

  void raiseCrisis() {
    crisisAlert = true;
    me.risk = 'High';
    notifyListeners();
  }

  void clearCrisis() {
    crisisAlert = false;
    notifyListeners();
  }
}

final appState = AppState();

// import 'package:flutter/material.dart';

// class Task {
//   final String title;
//   bool done;
//   Task(this.title, {this.done = false});
// }

// class Patient {
//   String name;
//   int age;
//   String diagnosis;
//   String risk; // Low | Medium | High
//   List<int> moods;
//   List<Task> tasks;
//   List<String> games;
//   List<String> notes;
//   Patient(this.name, this.age, this.diagnosis, this.risk, this.moods,
//       {List<Task>? tasks, List<String>? games, List<String>? notes})
//       : tasks = tasks ?? [],
//         games = games ?? [],
//         notes = notes ?? [];
// }

// class GameInfo {
//   final String name, emoji, why;
//   final Color color;
//   const GameInfo(this.name, this.emoji, this.why, this.color);
// }

// const games = [
//   GameInfo('Cat Café', '🐱', 'Calm, cozy and great for anxious cat lovers.',
//       Color(0xFFFFB38A)),
//   GameInfo('Garden Organizer', '🪴',
//       'Sorting plants helps quiet racing thoughts.', Color(0xFF8FD694)),
//   GameInfo('Cozy Kitchen', '🍲',
//       'Small repeatable steps give a sense of control.', Color(0xFFFFD36E)),
//   GameInfo('Story Quest', '📖', 'Your venting becomes a character and a quest.',
//       Color(0xFFB69CFF)),
//   GameInfo('Space Journey', '🚀',
//       'Breathing-paced flight for adventurous minds.', Color(0xFF7FA8FF)),
//   GameInfo('Deep-Sea Dive', '🌊', 'Slow dives paced to your breath.',
//       Color(0xFF58C7D8)),
//   GameInfo('Boxing', '🥊', 'A safe outlet for anger and tension.',
//       Color(0xFFFF8A8A)),
//   GameInfo('Racing', '🏎️', 'Quick focus bursts to lift low energy.',
//       Color(0xFFFF9FD0)),
// ];

// GameInfo suggestGame(int mood) {
//   if (mood <= 3) return games[0];
//   if (mood <= 5) return games[1];
//   if (mood <= 7) return games[4];
//   return games[5];
// }

// class AppState extends ChangeNotifier {
//   String role = 'Patient';
//   String userName = 'Sara';
//   bool crisisAlert = false;

//   final List<Patient> patients = [
//     Patient('Sara', 24, 'Generalized anxiety', 'Medium', [
//       5,
//       4,
//       4,
//       6,
//       5,
//       3,
//       5
//     ], tasks: [
//       Task('Brain-dump notebook (10 min)'),
//       Task('Breathing exercise')
//     ], games: [
//       'Cat Café',
//       'Garden Organizer'
//     ], notes: [
//       'Responds well to structured tasks.'
//     ]),
//     Patient('Omar', 29, 'Depression', 'High', [3, 2, 3, 2, 2, 3, 1],
//         tasks: [Task('Gratitude list', done: true)],
//         games: ['Story Quest'],
//         notes: ['Sleep disturbed. Monitor closely.']),
//     Patient('Nour', 21, 'Social anxiety', 'Low', [6, 6, 7, 7, 6, 8, 7],
//         tasks: [Task('Exposure ladder step 2')], games: ['Space Journey']),
//     Patient('Youssef', 34, 'Anger management', 'Medium', [4, 5, 3, 4, 6, 5, 5],
//         tasks: [Task('Anger diary')], games: ['Boxing', 'Story Quest']),
//   ];

//   Patient get me => patients.first;

//   void signIn(String r, String name) {
//     role = r;
//     if (name.trim().isNotEmpty) userName = name.trim();
//     if (r == 'Patient') me.name = userName;
//     notifyListeners();
//   }

//   void logMood(int v) {
//     me.moods.add(v);
//     notifyListeners();
//   }

//   void toggleTask(Task t) {
//     t.done = !t.done;
//     notifyListeners();
//   }

//   void assignTask(Patient p, String title) {
//     p.tasks.add(Task(title));
//     notifyListeners();
//   }

//   void addNote(Patient p, String n) {
//     p.notes.add(n);
//     notifyListeners();
//   }

//   void playedGame(String g) {
//     me.games.add(g);
//     notifyListeners();
//   }

//   void raiseCrisis() {
//     crisisAlert = true;
//     me.risk = 'High';
//     notifyListeners();
//   }

//   void clearCrisis() {
//     crisisAlert = false;
//     notifyListeners();
//   }
// }

// final appState = AppState();
