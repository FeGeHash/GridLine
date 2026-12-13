import '../core/theme/dashboard.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/races_provider.dart';

class UpcomingRaceCard extends StatefulWidget {
  const UpcomingRaceCard({super.key});

  @override
  State<UpcomingRaceCard> createState() => _UpcomingRaceCardState();
}

class _UpcomingRaceCardState extends State<UpcomingRaceCard> {
  Timer? _timer;
  int _days = 0;
  int _hours = 0;
  int _minutes = 0;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _updateCountdown();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) _updateCountdown();
    });
  }

  void _updateCountdown() {
    if (!mounted) return;
    final racesProvider = context.read<RacesProvider>();
    final nextRace = racesProvider.nextRace;

    if (nextRace == null) return;

    // Use first practice time, or race time as fallback
    final target = nextRace.firstPracticeDateTime ?? nextRace.raceDateTime;
    if (target == null) return;

    final now = DateTime.now();
    final diff = target.difference(now);

    if (diff.isNegative) {
      setState(() {
        _days = 0;
        _hours = 0;
        _minutes = 0;
        _seconds = 0;
      });
      return;
    }

    setState(() {
      _days = diff.inDays;
      _hours = diff.inHours % 24;
      _minutes = diff.inMinutes % 60;
      _seconds = diff.inSeconds % 60;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final racesProvider = context.watch<RacesProvider>();
    final nextRace = racesProvider.nextRace;

    final now = DateTime.now();
    final lastRace = nextRace?.raceDateTime;
    final seasonFinished = lastRace != null
        ? now.isAfter(lastRace.add(const Duration(hours: 4)))
        : now.year == 2026 && now.isAfter(DateTime.utc(2026, 12, 6, 17));
    if (seasonFinished) return const _SeasonEnd();

    if (nextRace == null) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color:
              theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Icon(Icons.event_busy,
                size: 64,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text('No Upcoming Race', style: theme.textTheme.titleMedium),
          ],
        ),
      );
    }

    // raceName already includes "Grand Prix" from the API
    final raceName = nextRace.raceName;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: dashboardPanel(theme.colorScheme.primary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Icon(Icons.event, size: 20),
                SizedBox(width: 10),
                Text(
                  'UPCOMING RACE',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                Spacer(),
                Text(
                  'SEE DETAILS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward, size: 14),
              ],
            ),
          ),
          const Divider(height: 1, indent: 20, endIndent: 20),
          // Race content with circuit image
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Circuit illustration placeholder
                Container(
                  width: 140,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: theme.colorScheme.surface.withValues(alpha: 0.5),
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Icon(
                    Icons.alt_route,
                    size: 48,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                ),
                const SizedBox(width: 16),
                // Race info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        raceName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        nextRace.circuit.circuitName,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.5),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Countdown
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _CountdownUnit(value: _days, label: 'd', isRed: true),
                          const SizedBox(width: 8),
                          _CountdownUnit(value: _hours, label: 'h'),
                          const SizedBox(width: 8),
                          _CountdownUnit(value: _minutes, label: 'm'),
                          const SizedBox(width: 8),
                          _CountdownUnit(value: _seconds, label: 's'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Session schedule - show actual data if available
          if (nextRace.firstPracticeDateTime != null ||
              nextRace.qualifyingDateTime != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  if (nextRace.firstPracticeDateTime != null)
                    Expanded(
                      child: _SessionInfo(
                        date: _formatShortDate(nextRace.firstPracticeDateTime!),
                        session:
                            'FP1 ${_formatShortTime(nextRace.firstPracticeDateTime!)}',
                        showDivider: true,
                      ),
                    ),
                  if (nextRace.qualifyingDateTime != null)
                    Expanded(
                      child: _SessionInfo(
                        date: _formatShortDate(nextRace.qualifyingDateTime!),
                        session:
                            'Qualifying ${_formatShortTime(nextRace.qualifyingDateTime!)}',
                        showDivider: nextRace.raceDateTime != null,
                      ),
                    ),
                  if (nextRace.raceDateTime != null)
                    Expanded(
                      child: _SessionInfo(
                        date: _formatShortDate(nextRace.raceDateTime!),
                        session:
                            'Race ${_formatShortTime(nextRace.raceDateTime!)}',
                        showDivider: false,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _formatShortDate(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }

  String _formatShortTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _CountdownUnit extends StatelessWidget {
  final int value;
  final String label;
  final bool isRed;

  const _CountdownUnit({
    required this.value,
    required this.label,
    this.isRed = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color:
                isRed ? theme.colorScheme.primary : theme.colorScheme.onSurface,
            fontStyle: FontStyle.italic,
            height: 1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
          ),
        ),
      ],
    );
  }
}

class _SessionInfo extends StatelessWidget {
  final String date;
  final String session;
  final bool showDivider;

  const _SessionInfo({
    required this.date,
    required this.session,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              Text(
                date,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                session,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Container(
            width: 1,
            height: 30,
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
      ],
    );
  }
}

class _SeasonEnd extends StatelessWidget {
  const _SeasonEnd({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return RacingFrame(
        reverse: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.calendar_month_outlined, color: accent, size: 19),
              const SizedBox(width: 10),
              const Text('UPCOMING RACE',
                  style: TextStyle(fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 17),
            const Text('End of season',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          ]),
        ));
  }
}
