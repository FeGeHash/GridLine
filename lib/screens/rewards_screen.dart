import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/models/daily_quiz.dart';
import '../core/models/driver_record.dart';
import '../core/providers/pro_provider.dart';
import '../core/providers/rewards.dart';
import 'pit_wall.dart';

class RewardsTile extends StatelessWidget {
  const RewardsTile({super.key});
  @override
  Widget build(BuildContext context) {
    final r = context.watch<ProProvider>().rewards;
    final accent = Theme.of(context).colorScheme.primary;
    return Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: Icon(Icons.quiz_outlined, color: accent),
              title: const Text('Daily quiz',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(r.answers.length == dailyCount
                  ? 'Complete  •  +${r.todayPoints} today'
                  : '${r.answers.length}/$dailyCount answered  •  Earn Pro'),
              trailing: Text('${r.balance} pts  ›',
                  style: TextStyle(color: accent, fontWeight: FontWeight.w800)),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const RewardsScreen())),
            )));
  }
}

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});
  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  late Future<DailyQuiz> deck = DriverRecord.load().then(DailyQuiz.new);
  bool busy = false;
  void alert(String text) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> perform(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
    } catch (_) {
      alert('Couldn’t save your progress. Try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> redeem(ProProvider pro) async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text('Unlock Pro for one month?'),
                content: const Text(
                    'Spend 1,000 points for one calendar month of Pro on this device. No payment or automatic renewal.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Spend 1,000 points'))
                ]));
    if (confirm != true || !mounted) return;
    await perform(() async {
      final ok = await pro.redeemMonth();
      alert(ok
          ? 'Pro unlocked for one month.'
          : 'Unable to redeem right now. Your points are unchanged.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final pro = context.watch<ProProvider>();
    final rewards = pro.rewards;
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    return Scaffold(
        appBar: AppBar(title: const Text('Daily quiz'), actions: [
          Padding(
              padding: const EdgeInsets.only(right: 18),
              child: Text('${rewards.balance} pts',
                  style: TextStyle(
                      color: accent,
                      fontSize: 18,
                      fontWeight: FontWeight.w900)))
        ]),
        body: SafeArea(
            child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: !rewards.ready
                        ? Center(
                            child: rewards.failed
                                ? TextButton(
                                    onPressed: rewards.load,
                                    child: const Text('Retry loading rewards'))
                                : const CircularProgressIndicator())
                        : SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(18, 10, 18, 40),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: Icon(Icons.sports_score,
                                          color: accent),
                                      title: const Text('Race predictions'),
                                      subtitle: const Text(
                                          'Earn up to 120 more points per race. Save before qualifying, then score after the race.'),
                                      trailing: const Icon(Icons.chevron_right),
                                      onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (_) => const PitWall(
                                                  predictions: true)))),
                                  if (rewards.clockBehind)
                                    const Text(
                                        'Check your device date to continue.')
                                  else
                                    FutureBuilder<DailyQuiz>(
                                        future: deck,
                                        builder: (context, state) {
                                          if (state.hasError)
                                            return TextButton(
                                                onPressed: () => setState(() =>
                                                    deck = DriverRecord.load()
                                                        .then(DailyQuiz.new)),
                                                child:
                                                    const Text('Retry quiz'));
                                          if (!state.hasData)
                                            return const LinearProgressIndicator();
                                          return _Round(
                                              key: ValueKey(rewards.day),
                                              quiz: state.data!,
                                              day: rewards.day,
                                              rewards: rewards,
                                              onAnswer: busy
                                                  ? null
                                                  : (i, q, choice) =>
                                                      perform(() async {
                                                        if (!await rewards
                                                            .answer(rewards.day,
                                                                i, q, choice))
                                                          alert(
                                                              'Quiz changed. Check today’s questions.');
                                                      }));
                                        }),
                                  const SizedBox(height: 18),
                                  Container(
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                          gradient: LinearGradient(colors: [
                                            accent.withValues(alpha: .18),
                                            theme.colorScheme.surface
                                          ]),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                              color: accent.withValues(
                                                  alpha: .45))),
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Text('ONE MONTH OF PRO',
                                                style: theme
                                                    .textTheme.titleMedium
                                                    ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        letterSpacing: 1)),
                                            const SizedBox(height: 12),
                                            LinearProgressIndicator(
                                                value: (rewards.balance /
                                                        passPrice)
                                                    .clamp(0, 1),
                                                color: accent,
                                                backgroundColor: Colors.white12,
                                                minHeight: 6,
                                                borderRadius:
                                                    BorderRadius.circular(6)),
                                            const SizedBox(height: 10),
                                            Text(
                                                '${rewards.balance} / 1,000 points',
                                                style: theme
                                                    .textTheme.titleMedium),
                                            if (rewards.active)
                                              Text(
                                                  'Pass ends ${DateFormat.yMMMd().add_jm().format(rewards.expires!.toLocal())}. No automatic renewal.')
                                            else if (pro.isPro)
                                              const Text(
                                                  'Pro is active. Keep earning points for later.')
                                            else if (rewards.balance >=
                                                passPrice)
                                              FilledButton(
                                                  onPressed: busy ||
                                                          pro.busy ||
                                                          rewards.clockBehind
                                                      ? null
                                                      : () => redeem(pro),
                                                  child: const Text(
                                                      'Redeem one month'))
                                            else
                                              Text(
                                                  '${passPrice - rewards.balance} more to unlock Pro for free.'),
                                            const SizedBox(height: 8),
                                            Text(
                                                'Points and passes are saved on this device. Clearing app data can erase them.',
                                                style:
                                                    theme.textTheme.bodySmall)
                                          ])),
                                  const SizedBox(height: 14),

                                ]))))));
  }
}

class _Round extends StatefulWidget {
  const _Round(
      {super.key,
      required this.quiz,
      required this.day,
      required this.rewards,
      required this.onAnswer});
  final DailyQuiz quiz;
  final int day;
  final Rewards rewards;
  final void Function(int, QuizQuestion, String)? onAnswer;
  @override
  State<_Round> createState() => _RoundState();
}

class _RoundState extends State<_Round> {
  late final questions = widget.quiz.forDay(widget.day);
  late int index = widget.rewards.answers.length;
  @override
  Widget build(BuildContext context) {
    final r = widget.rewards;
    final theme = Theme.of(context);
    final answers = r.answers;
    if (index >= dailyCount) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Icon(Icons.emoji_events_outlined,
            size: 54, color: theme.colorScheme.primary),
        Text('${r.todayPoints ~/ answerPoints} of $dailyCount correct',
            textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
        Text('+${r.todayPoints} points today  •  Next quiz at 00:00 UTC',
            textAlign: TextAlign.center),
        const SizedBox(height: 12),
        for (final (i, q) in questions.indexed)
          ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                  answers[i] == q.answer
                      ? Icons.check_circle
                      : Icons.cancel_outlined,
                  color: answers[i] == q.answer
                      ? Colors.greenAccent
                      : Colors.redAccent),
              title: Text(q.record.title),
              subtitle: Text('${q.answer}  •  ${q.record.value}'))
      ]);
    }
    final q = questions[index];
    final selected = answers.elementAtOrNull(index);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('DRIVER RECORDS    /    ${index + 1} OF $dailyCount',
          style: theme.textTheme.labelLarge
              ?.copyWith(letterSpacing: 1.5, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      Row(children: [
        for (int i = 0; i < dailyCount; i++)
          Expanded(
              child: Container(
                  height: 4,
                  margin: const EdgeInsets.only(right: 4),
                  color: i >= answers.length
                      ? Colors.white24
                      : answers[i] == questions[i].answer
                          ? Colors.greenAccent
                          : Colors.redAccent))
      ]),
      const SizedBox(height: 20),
      Text('Who holds this record?', style: theme.textTheme.bodyMedium),
      const SizedBox(height: 6),
      Text(q.record.title,
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text('${q.record.value}  •  Through Abu Dhabi 2026',
          style: theme.textTheme.bodySmall),
      const SizedBox(height: 14),
      for (final (i, option) in q.options.indexed)
        Card(
            margin: const EdgeInsets.only(bottom: 8),
            clipBehavior: Clip.antiAlias,
            color: selected == null
                ? null
                : option == q.answer
                    ? Colors.green.withValues(alpha: .28)
                    : selected == option
                        ? Colors.red.withValues(alpha: .24)
                        : null,
            child: ListTile(
                leading: Text('ABCD'[i],
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                title: Text(option),
                trailing: selected != null && option == q.answer
                    ? const Icon(Icons.check_circle, color: Colors.greenAccent)
                    : selected == option
                        ? const Icon(Icons.close, color: Colors.redAccent)
                        : null,
                onTap: selected != null || widget.onAnswer == null
                    ? null
                    : () {
                        if (widget.day == r.day)
                          widget.onAnswer!(index, q, option);
                        else
                          r.refresh();
                      })),
      if (selected == null)
        Text('10 points per correct answer  •  Resets at 00:00 UTC',
            style: theme.textTheme.bodySmall)
      else ...[
        Text(selected == q.answer
            ? 'Correct!  +10 points'
            : 'The answer is ${q.answer}.'),
        const SizedBox(height: 6),
        FilledButton(
            onPressed: () {
              setState(() => index++);
              Scrollable.of(context).position.jumpTo(0);
            },
            child:
                Text(index == dailyCount - 1 ? 'See results' : 'Next question'))
      ]
    ]);
  }
}
