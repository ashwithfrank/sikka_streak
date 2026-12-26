enum Mode { increasing, reverse, flat }

class Challenge {
  Challenge({required this.days, required this.mode, required this.start,
      this.flat = 50, Set<int>? done}) : done = done ?? {};

  final int days, flat;
  final Mode mode;
  final DateTime start;
  final Set<int> done; // day numbers, starting at 1

  int amount(int day) => switch (mode) {
        Mode.increasing => day,
        Mode.reverse => days - day + 1,
        Mode.flat => flat,
      };

  DateTime dateOf(int day) =>
      DateTime(start.year, start.month, start.day + day - 1);

  /// Day number for [now]. Can exceed [days] once the challenge has ended.
  int dayOn(DateTime now) =>
      DateTime.utc(now.year, now.month, now.day)
          .difference(DateTime.utc(start.year, start.month, start.day))
          .inDays + 1;

  int get saved => done.fold(0, (s, d) => s + amount(d));
  int get goal => Iterable.generate(days, (i) => amount(i + 1))
      .fold(0, (a, b) => a + b);

  /// One missed day per calendar month is forgiven (streak freeze).
  ({int current, int best}) streak(DateTime now) {
    final today = dayOn(now);
    final frozen = <int>{};
    var run = 0, best = 0;
    for (var d = 1; d <= today && d <= days; d++) {
      final date = dateOf(d);
      if (done.contains(d)) {
        run++;
        if (run > best) best = run;
      } else if (d != today && !(run > 0 && frozen.add(date.year * 12 + date.month))) {
        run = 0;
      }
    }
    return (current: run, best: best);
  }

  Map<String, dynamic> toJson() => {
        'days': days, 'mode': mode.name, 'flat': flat,
        'start': start.toIso8601String(), 'done': done.toList(),
      };

  factory Challenge.fromJson(Map<String, dynamic> j) => Challenge(
        days: j['days'], mode: Mode.values.byName(j['mode']), flat: j['flat'],
        start: DateTime.parse(j['start']),
        done: (j['done'] as List).cast<int>().toSet(),
      );
}
