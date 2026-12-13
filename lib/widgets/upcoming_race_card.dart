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
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateCountdown());
  }

  void _updateCountdown() {
    final racesProvider = context.read<RacesProvider>();
    final nextRace = racesProvider.nextRace;

    if (nextRace?.firstPracticeDate != null) {
      final target = nextRace!.firstPracticeDate!;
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
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final racesProvider = context.watch<RacesProvider>();
    final nextRace = racesProvider.nextRace;

    if (nextRace == null) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Icon(Icons.event_busy, size: 64, color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text('No Upcoming Race', style: theme.textTheme.titleMedium),
          ],
        ),
      );
    }

    final raceName = '${nextRace.raceName} Grand Prix';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Icon(Icons.event, color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 10),
                Text(
                  'UPCOMING RACE',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                Text(
                  'SEE DETAILS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward,
                  size: 14,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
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
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 16,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              raceName,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        nextRace.circuit?.circuitName ?? '',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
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
          // Session schedule
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: _SessionInfo(
                    date: 'Fri, 23 May',
                    session: 'FP1 13:30',
                    showDivider: true,
                  ),
                ),
                Expanded(
                  child: _SessionInfo(
                    date: 'Sat, 24 May',
                    session: 'Qualifying 16:00',
                    showDivider: true,
                  ),
                ),
                Expanded(
                  child: _SessionInfo(
                    date: 'Sun, 25 May',
                    session: 'Race 15:00',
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
            color: isRed ? theme.colorScheme.primary : theme.colorScheme.onSurface,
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
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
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
