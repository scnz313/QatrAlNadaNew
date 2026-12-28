import 'dart:math';

/// Four-grade SM-2 review rating tuned for mobile study sessions.
enum ReviewQuality { again, hard, good, easy }

/// Persisted SM-2 spaced-repetition state for a single flashcard.
///
/// Stored locally in `SharedPreferences` under `qatr_v3_flashcard_reviews`.
class FlashcardReviewState {
  final int repetitions;
  final int intervalDays;
  final double easeFactor;
  final int lapses;
  final int dueAtMs;
  final int lastReviewedAtMs;

  const FlashcardReviewState({
    this.repetitions = 0,
    this.intervalDays = 0,
    this.easeFactor = 2.5,
    this.lapses = 0,
    this.dueAtMs = 0,
    this.lastReviewedAtMs = 0,
  });

  static const int masteryIntervalDays = 21;
  static const Duration againDelay = Duration(minutes: 10);

  bool get isNew => lastReviewedAtMs == 0;
  bool get isMastered => intervalDays >= masteryIntervalDays;

  bool isDue([DateTime? now]) {
    if (isNew) return true;
    final t = (now ?? DateTime.now()).millisecondsSinceEpoch;
    return dueAtMs <= t;
  }

  /// Computes the next SM-2 scheduling state for [quality].
  FlashcardReviewState schedule(ReviewQuality quality, {DateTime? now}) {
    final ts = now ?? DateTime.now();
    final nowMs = ts.millisecondsSinceEpoch;
    double ef = easeFactor;
    int reps = repetitions;
    int interval = intervalDays;
    int nextLapses = lapses;
    int nextDueMs;

    switch (quality) {
      case ReviewQuality.again:
        reps = 0;
        interval = 0;
        nextLapses += 1;
        ef = max(1.3, ef - 0.20);
        nextDueMs = ts.add(againDelay).millisecondsSinceEpoch;
        break;
      case ReviewQuality.hard:
        if (reps == 0) {
          reps = 1;
          interval = 1;
        } else {
          interval = max(interval + 1, (interval * 1.2).round());
        }
        ef = max(1.3, ef - 0.15);
        nextDueMs = ts.add(Duration(days: interval)).millisecondsSinceEpoch;
        break;
      case ReviewQuality.good:
        if (reps == 0) {
          interval = 1;
        } else if (reps == 1) {
          interval = 6;
        } else {
          interval = max(interval + 1, (interval * ef).round());
        }
        reps += 1;
        nextDueMs = ts.add(Duration(days: interval)).millisecondsSinceEpoch;
        break;
      case ReviewQuality.easy:
        if (reps == 0) {
          interval = 4;
        } else if (reps == 1) {
          interval = 9;
        } else {
          interval = max(interval + 1, (interval * ef * 1.3).round());
        }
        reps += 1;
        ef = min(3.2, ef + 0.15);
        nextDueMs = ts.add(Duration(days: interval)).millisecondsSinceEpoch;
        break;
    }

    return FlashcardReviewState(
      repetitions: reps,
      intervalDays: interval,
      easeFactor: double.parse(ef.toStringAsFixed(2)),
      lapses: nextLapses,
      dueAtMs: nextDueMs,
      lastReviewedAtMs: nowMs,
    );
  }

  /// Concise human-readable interval preview (e.g. `10m`, `1d`, `6d`, `3w`, `2mo`).
  static String formatInterval(
    ReviewQuality quality,
    FlashcardReviewState? current, {
    required bool isArabic,
  }) {
    final next = (current ?? const FlashcardReviewState()).schedule(quality);
    if (quality == ReviewQuality.again || next.intervalDays == 0) {
      return isArabic ? '١٠ د' : '10m';
    }
    final d = next.intervalDays;
    if (d < 14) {
      return isArabic ? '$d ي' : '${d}d';
    }
    if (d < 60) {
      final w = (d / 7).round();
      return isArabic ? '$w أ' : '${w}w';
    }
    final mo = (d / 30).round();
    return isArabic ? '$mo ش' : '${mo}mo';
  }

  Map<String, dynamic> toJson() => {
        'r': repetitions,
        'i': intervalDays,
        'e': easeFactor,
        'l': lapses,
        'd': dueAtMs,
        't': lastReviewedAtMs,
      };

  factory FlashcardReviewState.fromJson(Map<String, dynamic> json) {
    return FlashcardReviewState(
      repetitions: (json['r'] as num?)?.toInt() ?? 0,
      intervalDays: (json['i'] as num?)?.toInt() ?? 0,
      easeFactor: ((json['e'] as num?)?.toDouble() ?? 2.5).clamp(1.3, 3.2),
      lapses: (json['l'] as num?)?.toInt() ?? 0,
      dueAtMs: (json['d'] as num?)?.toInt() ?? 0,
      lastReviewedAtMs: (json['t'] as num?)?.toInt() ?? 0,
    );
  }
}
