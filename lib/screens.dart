import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'logic.dart';
import 'main.dart';

String rupees(int n) {
  final s = '$n';
  if (s.length <= 3) return '₹$s';
  final head = s.substring(0, s.length - 3)
      .replaceAllMapped(RegExp(r'\B(?=(\d\d)+$)'), (_) => ',');
  return '₹$head,${s.substring(s.length - 3)}';
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.color});
  final Widget child;
  final Color? color;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color ?? Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(24),
        ),
        child: child,
      );
}

Widget stat(BuildContext context, String value, String label) => Expanded(
      child: Panel(
        child: Column(children: [
          FittedBox(child: Text(value, style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700))),
          Text(label),
        ]),
      ),
    );

class Setup extends StatefulWidget {
  const Setup({super.key, required this.onStart});
  final void Function(Challenge) onStart;
  @override
  State<Setup> createState() => _SetupState();
}

class _SetupState extends State<Setup> {
  final days = TextEditingController(text: '100');
  final flat = TextEditingController(text: '50');
  var mode = Mode.increasing;

  @override
  void dispose() {
    days.dispose();
    flat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = int.tryParse(days.text) ?? 0;
    final f = int.tryParse(flat.text) ?? 0;
    final valid = n >= 7 && n <= 365 && (mode != Mode.flat || (f > 0 && f <= 10000));
    final c = Challenge(days: valid ? n : 0, mode: mode, flat: f, start: DateTime.now());
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          Panel(
            color: ink,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.savings, color: marigold, size: 48),
              const SizedBox(height: 16),
              Text('Start your gullak',
                  style: text.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Keep the money in your own piggy bank or account. This app only keeps count.',
                  style: TextStyle(color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 24),
          Wrap(spacing: 8, children: [
            for (final d in [30, 100, 365])
              ChoiceChip(label: Text('$d days'), selected: n == d,
                  onSelected: (_) => setState(() => days.text = '$d')),
          ]),
          TextField(controller: days, keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Number of days (7 to 365)')),
          const SizedBox(height: 24),
          SegmentedButton<Mode>(
            segments: const [
              ButtonSegment(value: Mode.increasing, label: Text('Rising')),
              ButtonSegment(value: Mode.reverse, label: Text('Falling')),
              ButtonSegment(value: Mode.flat, label: Text('Fixed')),
            ],
            selected: {mode},
            onSelectionChanged: (s) => setState(() => mode = s.first),
          ),
          if (mode == Mode.flat)
            TextField(controller: flat, keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Rupees per day (up to 10000)')),
          const SizedBox(height: 32),
          if (valid)
            Panel(child: Column(children: [
              const Text('You will save'),
              Text(rupees(c.goal), style: text.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
            ])),
          const SizedBox(height: 16),
          FilledButton(
              onPressed: valid ? () => widget.onStart(c) : null,
              child: const Text('Start challenge')),
        ]),
      ),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key, required this.c, required this.onChange});
  final Challenge c;
  final void Function(Challenge?) onChange;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  var tab = 0;
  Challenge get c => widget.c;

  void toggle(int day) {
    HapticFeedback.mediumImpact();
    c.done.contains(day) ? c.done.remove(day) : c.done.add(day);
    widget.onChange(c);
  }

  Future<void> stop() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('End this challenge?'),
        content: Text('You recorded ${rupees(c.saved)} over ${c.done.length} days. '
            'Ending it erases this history.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Keep going')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('End challenge')),
        ],
      ),
    );
    if (yes == true) widget.onChange(null);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(['Sikka Streak', 'Calendar', 'Badges', 'Settings'][tab],
            style: const TextStyle(fontWeight: FontWeight.w800))),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: KeyedSubtree(key: ValueKey(tab),
              child: [today, calendar, badges, settings][tab]()),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.savings_outlined), selectedIcon: Icon(Icons.savings), label: 'Today'),
            NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Calendar'),
            NavigationDestination(icon: Icon(Icons.military_tech_outlined), selectedIcon: Icon(Icons.military_tech), label: 'Badges'),
            NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
          ],
        ),
      );

  Widget today() {
    final now = DateTime.now();
    final day = c.dayOn(now);
    final active = day >= 1 && day <= c.days;
    final done = c.done.contains(day);
    final text = Theme.of(context).textTheme;
    final streak = c.streak(now);
    const white = TextStyle(color: Colors.white70);
    return ListView(padding: const EdgeInsets.all(20), children: [
      Panel(
        color: ink,
        child: Column(children: [
          Text(active ? 'Day $day of ${c.days}'
              : day < 1 ? 'Check your phone date' : 'Challenge finished', style: white),
          const SizedBox(height: 20),
          Stack(alignment: Alignment.center, children: [
            SizedBox.square(dimension: 244, child: CircularProgressIndicator(
                value: c.saved / c.goal, strokeWidth: 8, color: marigold,
                backgroundColor: Colors.white12)),
            Material(
              color: done ? marigold : Colors.white10,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: active ? () => toggle(day) : null,
                child: SizedBox.square(
                  dimension: 212,
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(rupees(active ? c.amount(day) : c.saved),
                        style: text.displayMedium?.copyWith(
                            fontWeight: FontWeight.w800, color: done ? ink : Colors.white)),
                    Text(!active ? 'recorded' : done ? 'Saved. Tap to undo' : 'Tap when saved',
                        style: TextStyle(color: done ? ink : Colors.white70)),
                  ]),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          Text('${rupees(c.saved)} of ${rupees(c.goal)} (self-reported)', style: white),
        ]),
      ),
      const SizedBox(height: 12),
      Row(children: [
        stat(context, '${streak.current}', 'Streak'),
        const SizedBox(width: 12),
        stat(context, '${streak.best}', 'Best'),
        const SizedBox(width: 12),
        stat(context, '${c.done.length}', 'Days saved'),
      ]),
      const SizedBox(height: 16),
      const Text('One missed day each month is forgiven.', textAlign: TextAlign.center),
    ]);
  }

  Widget calendar() {
    final day = c.dayOn(DateTime.now());
    final colors = Theme.of(context).colorScheme;
    return Column(children: [
      const Padding(padding: EdgeInsets.all(12),
          child: Text('Tap a past day to catch up or undo.')),
      Expanded(
        child: GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 64, crossAxisSpacing: 6, mainAxisSpacing: 6),
          itemCount: c.days,
          itemBuilder: (_, i) {
            final d = i + 1, done = c.done.contains(i + 1);
            final date = c.dateOf(d);
            return Material(
              color: done ? marigold : d <= day
                  ? colors.surfaceContainerHighest : Colors.transparent,
              shape: CircleBorder(side: BorderSide(
                  color: d == day ? colors.primary : colors.outlineVariant,
                  width: d == day ? 3 : 1)),
              child: Tooltip(
                message: 'Day $d, ${date.day}/${date.month}, ${rupees(c.amount(d))}',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: d <= day ? () => toggle(d) : null,
                  child: Center(child: Text('$d',
                      style: TextStyle(color: done ? Colors.black : null))),
                ),
              ),
            );
          },
        ),
      ),
    ]);
  }

  Widget badges() {
    final best = c.streak(DateTime.now()).best;
    final pct = c.saved / c.goal;
    final list = [
      ('First coin', 'Record one day', c.done.isNotEmpty),
      ('One week', '7-day streak', best >= 7),
      ('One month', '30-day streak', best >= 30),
      ('Halfway', 'Save half the goal', pct >= .5),
      ('Full gullak', 'Save the whole goal', pct >= 1),
    ];
    return ListView(children: [
      for (final (name, how, won) in list)
        ListTile(
          leading: Icon(won ? Icons.stars : Icons.lock_outline,
              color: won ? marigold : null, size: 36),
          title: Text(name),
          subtitle: Text(won ? 'Earned' : how),
        ),
    ]);
  }

  Widget settings() => ListView(padding: const EdgeInsets.all(20), children: [
        const Panel(child: Text('Your records stay on this phone. Sikka Streak '
            'never collects or moves money. Uninstalling the app erases them.')),
        const SizedBox(height: 12),
        ListTile(
          leading: const Icon(Icons.flag_outlined),
          title: const Text('End challenge'),
          subtitle: const Text('Erases this history and starts over'),
          onTap: stop,
        ),
        const AboutListTile(
          icon: Icon(Icons.info_outline),
          applicationName: 'Sikka Streak',
          applicationVersion: '1.0.0',
        ),
      ]);
}
