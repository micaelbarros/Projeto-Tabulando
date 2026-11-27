import 'app_settings.dart';
import 'duck_customization.dart';

/// Progress metrics for a single multiplication table (1..10).
class TableProgress {
  const TableProgress({
    required this.tableNumber,
    this.bestStars = 0,
    this.bestScore = 0,
    this.attempts = 0,
    this.bestAccuracy = 0.0,
  });

  final int tableNumber;
  final int bestStars;
  final int bestScore;
  final int attempts;
  final double bestAccuracy;

  bool get isMastered => bestStars >= 3;

  TableProgress copyWith({
    int? bestStars,
    int? bestScore,
    int? attempts,
    double? bestAccuracy,
  }) {
    return TableProgress(
      tableNumber: tableNumber,
      bestStars: bestStars ?? this.bestStars,
      bestScore: bestScore ?? this.bestScore,
      attempts: attempts ?? this.attempts,
      bestAccuracy: bestAccuracy ?? this.bestAccuracy,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'tableNumber': tableNumber,
      'bestStars': bestStars,
      'bestScore': bestScore,
      'attempts': attempts,
      'bestAccuracy': bestAccuracy,
    };
  }

  factory TableProgress.fromJson(Map<String, Object?> json) {
    return TableProgress(
      tableNumber: (json['tableNumber'] as num?)?.toInt() ?? 1,
      bestStars: (json['bestStars'] as num?)?.toInt() ?? 0,
      bestScore: (json['bestScore'] as num?)?.toInt() ?? 0,
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
      bestAccuracy: (json['bestAccuracy'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Offline-first student gamification profile persisted locally.
class StudentProgress {
  const StudentProgress({
    this.studentName = 'Patinho',
    this.duckStyle = const DuckCustomization(),
    this.settings = const AppSettings(),
    this.totalXp = 0,
    this.streakDays = 0,
    this.lastPlayedDate,
    this.totalQuizzesCompleted = 0,
    this.totalCorrectAnswers = 0,
    this.tables = const <int, TableProgress>{},
    this.mixedBestStars = 0,
    this.mixedBestScore = 0,
    this.unlockedAchievementIds = const <String>{},
  });

  final String studentName;
  final DuckCustomization duckStyle;
  final AppSettings settings;
  final int totalXp;
  final int streakDays;
  final String? lastPlayedDate;
  final int totalQuizzesCompleted;
  final int totalCorrectAnswers;
  final Map<int, TableProgress> tables;
  final int mixedBestStars;
  final int mixedBestScore;
  final Set<String> unlockedAchievementIds;

  TableProgress progressForTable(int tableNumber) {
    return tables[tableNumber] ?? TableProgress(tableNumber: tableNumber);
  }

  int get totalStars {
    int sum = 0;
    for (int i = 1; i <= 10; i++) {
      sum += progressForTable(i).bestStars;
    }
    return sum;
  }

  int get maxTableStars => 30;

  int get masteredTablesCount {
    int count = 0;
    for (int i = 1; i <= 10; i++) {
      if (progressForTable(i).isMastered) {
        count++;
      }
    }
    return count;
  }

  int get level => (totalXp ~/ 250) + 1;

  int get xpIntoLevel => totalXp % 250;

  double get levelProgress => xpIntoLevel / 250.0;

  String get rankTitle {
    if (level >= 10) return 'Lenda da Matemática';
    if (level >= 6) return 'Mestre da Tabuada';
    if (level >= 3) return 'Patinho Explorador';
    return 'Patinho Curioso';
  }

  StudentProgress copyWith({
    String? studentName,
    DuckCustomization? duckStyle,
    AppSettings? settings,
    int? totalXp,
    int? streakDays,
    String? lastPlayedDate,
    int? totalQuizzesCompleted,
    int? totalCorrectAnswers,
    Map<int, TableProgress>? tables,
    int? mixedBestStars,
    int? mixedBestScore,
    Set<String>? unlockedAchievementIds,
  }) {
    return StudentProgress(
      studentName: studentName ?? this.studentName,
      duckStyle: duckStyle ?? this.duckStyle,
      settings: settings ?? this.settings,
      totalXp: totalXp ?? this.totalXp,
      streakDays: streakDays ?? this.streakDays,
      lastPlayedDate: lastPlayedDate ?? this.lastPlayedDate,
      totalQuizzesCompleted:
          totalQuizzesCompleted ?? this.totalQuizzesCompleted,
      totalCorrectAnswers: totalCorrectAnswers ?? this.totalCorrectAnswers,
      tables: tables ?? this.tables,
      mixedBestStars: mixedBestStars ?? this.mixedBestStars,
      mixedBestScore: mixedBestScore ?? this.mixedBestScore,
      unlockedAchievementIds:
          unlockedAchievementIds ?? this.unlockedAchievementIds,
    );
  }

  Map<String, Object?> toJson() {
    final Map<String, Object?> serializedTables = <String, Object?>{};
    tables.forEach((int key, TableProgress value) {
      serializedTables[key.toString()] = value.toJson();
    });
    return <String, Object?>{
      'studentName': studentName,
      'duckStyle': duckStyle.toJson(),
      'settings': settings.toJson(),
      'totalXp': totalXp,
      'streakDays': streakDays,
      'lastPlayedDate': lastPlayedDate,
      'totalQuizzesCompleted': totalQuizzesCompleted,
      'totalCorrectAnswers': totalCorrectAnswers,
      'tables': serializedTables,
      'mixedBestStars': mixedBestStars,
      'mixedBestScore': mixedBestScore,
      'unlockedAchievementIds': unlockedAchievementIds.toList(),
    };
  }

  factory StudentProgress.fromJson(Map<String, Object?> json) {
    final Map<int, TableProgress> parsedTables = <int, TableProgress>{};
    final Object? rawTables = json['tables'];
    if (rawTables is Map<Object?, Object?>) {
      rawTables.forEach((Object? key, Object? value) {
        final int? tableNum = int.tryParse(key.toString());
        if (tableNum != null && value is Map<Object?, Object?>) {
          final Map<String, Object?> casted = <String, Object?>{};
          value.forEach((Object? k, Object? v) {
            if (k is String) casted[k] = v;
          });
          parsedTables[tableNum] = TableProgress.fromJson(casted);
        }
      });
    }

    final Set<String> parsedAchievements = <String>{};
    final Object? rawAchievements = json['unlockedAchievementIds'];
    if (rawAchievements is List<Object?>) {
      for (final Object? entry in rawAchievements) {
        if (entry is String) parsedAchievements.add(entry);
      }
    }

    DuckCustomization parsedDuck = const DuckCustomization();
    final Object? rawDuck = json['duckStyle'];
    if (rawDuck is Map<Object?, Object?>) {
      final Map<String, Object?> casted = <String, Object?>{};
      rawDuck.forEach((Object? k, Object? v) {
        if (k is String) casted[k] = v;
      });
      parsedDuck = DuckCustomization.fromJson(casted);
    }

    AppSettings parsedSettings = const AppSettings();
    final Object? rawSettings = json['settings'];
    if (rawSettings is Map<Object?, Object?>) {
      final Map<String, Object?> casted = <String, Object?>{};
      rawSettings.forEach((Object? k, Object? v) {
        if (k is String) casted[k] = v;
      });
      parsedSettings = AppSettings.fromJson(casted);
    }

    final String rawName = (json['studentName'] as String?)?.trim() ?? '';

    return StudentProgress(
      studentName: rawName.isEmpty ? 'Patinho' : rawName,
      duckStyle: parsedDuck,
      settings: parsedSettings,
      totalXp: (json['totalXp'] as num?)?.toInt() ?? 0,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
      lastPlayedDate: json['lastPlayedDate'] as String?,
      totalQuizzesCompleted:
          (json['totalQuizzesCompleted'] as num?)?.toInt() ?? 0,
      totalCorrectAnswers: (json['totalCorrectAnswers'] as num?)?.toInt() ?? 0,
      tables: parsedTables,
      mixedBestStars: (json['mixedBestStars'] as num?)?.toInt() ?? 0,
      mixedBestScore: (json['mixedBestScore'] as num?)?.toInt() ?? 0,
      unlockedAchievementIds: parsedAchievements,
    );
  }
}
