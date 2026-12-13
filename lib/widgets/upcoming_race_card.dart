import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/races_provider.dart';
import '../core/theme/theme_data.dart';
import 'package:intl/intl.dart';

class UpcomingRaceCard extends StatelessWidget {
  const UpcomingRaceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final races = context.watch<RacesProvider>();
    final nextRace = races.nextRace;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.flag_outlined,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'UPCOMING RACE',
                      style: theme.textTheme.labelLarge,
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    'SEE DETAILS →',
                    style: theme.textTheme.labelMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (nextRace != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Race name and circuit
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '${nextRace.round}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nextRace.raceName,
                              style: theme.textTheme.titleLarge,
                            ),
                            Text(
                              nextRace.circuit.circuitName,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                              ),
                            ),
                            Text(
                              nextRace.circuit.location,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Countdown
                  _CountdownDisplay(
                    raceDate: nextRace.date,
                    raceTime: nextRace.time,
                  ),
                  const SizedBox(height: 16),
                  // Race date
                  Text(
                    DateFormat('EEEE, MMMM d, yyyy').format(
                      DateTime.parse(nextRace.date),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              )
            else
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'No upcoming races',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CountdownDisplay extends StatefulWidget {
  final String raceDate;
  final String? raceTime;

  const _CountdownDisplay({
    required this.raceDate,
    this.raceTime,
  });

  @override
  State<_CountdownDisplay> createState() => _CountdownDisplayState();
}

class _CountdownDisplayState extends State<_CountdownDisplay> {
  late DateTime _targetDate;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateTargetDate();
    _updateCountdown();
  }

  void _updateTargetDate() {
    try {
      if (widget.raceTime != null) {
        _targetDate = DateTime.parse('${widget.raceDate}T${widget.raceTime}Z')
            .toLocal();
      } else {
        _targetDate = DateTime.parse('${widget.raceDate}T14:00:00Z').toLocal();
      }
    } catch (e) {
      _targetDate = DateTime.now().add(const Duration(days: 7));
    }
  }

  void _updateCountdown() {
    setState(() {
      _remaining = _targetDate.difference(DateTime.now());
      if (_remaining.isNegative) {
        _remaining = Duration.zero;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = _remaining.inDays;
    final hours = _remaining.inHours.remainder(24);
    final minutes = _remaining.inMinutes.remainder(60);
    final seconds = _remaining.inSeconds.remainder(60);

    return Row(
      children: [
        _CountdownUnit(
          value: days,
          label: 'D',
          theme: theme,
        ),
        const Text(':', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        _CountdownUnit(
          value: hours,
          label: 'H',
          theme: theme,
        ),
        const Text(':', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        _CountdownUnit(
          value: minutes,
          label: 'M',
          theme: theme,
        ),
        const Text(':', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        _CountdownUnit(
          value: seconds,
          label: 'S',
          theme: theme,
        ),
      ],
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}

class _CountdownUnit extends StatelessWidget {
  final int value;
  final String label;
  final ThemeData theme;

  const _CountdownUnit({
    required this.value,
    required this.label,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 64,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.3),
            ),
          ),
          child: Center(
            child: Text(
              value.toString().padLeft(2, '0'),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall,
        ),
      ],
    );
  }
}
