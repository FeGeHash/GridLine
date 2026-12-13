import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/races_provider.dart';
import '../core/providers/pro_provider.dart';
import 'pro_unlock_screen.dart';

class RaceWeekendScreen extends StatelessWidget {
  final String? raceId;

  const RaceWeekendScreen({super.key, this.raceId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final proProvider = context.watch<ProProvider>();
    final racesProvider = context.watch<RacesProvider>();

    if (!proProvider.isPro) {
      return _buildLockedScreen(context);
    }

    final race = raceId != null
        ? racesProvider.races.where((r) => r.round == raceId).firstOrNull
        : racesProvider.nextRace;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          race?.raceName.toUpperCase() ?? 'RACE WEEKEND',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [theme.colorScheme.primary, theme.colorScheme.tertiary ?? theme.colorScheme.primary],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.star, color: Colors.white, size: 14),
                const SizedBox(width: 6),
                Text(
                  'PRO',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: race != null
          ? ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _RaceHeader(race: race, theme: theme),
                const SizedBox(height: 16),
                _SessionSchedule(race: race, theme: theme),
                const SizedBox(height: 16),
                _CountdownTimer(race: race, theme: theme),
                const SizedBox(height: 16),
                _CircuitInfo(race: race, theme: theme),
                const SizedBox(height: 100),
              ],
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy, size: 64, color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text(
                    'No race weekend data available',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildLockedScreen(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [theme.colorScheme.surface, Colors.black],
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          theme.colorScheme.primary.withValues(alpha: 0.2),
                          Colors.transparent,
                        ],
                      ),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(Icons.schedule, size: 60, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Race Weekend PRO',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Full weekend schedule, session results, personalized countdowns, and session reminders.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ProUnlockScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'UNLOCK PRO',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RaceHeader extends StatelessWidget {
  final dynamic race;
  final ThemeData theme;

  const _RaceHeader({required this.race, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.15),
            (theme.colorScheme.tertiary ?? theme.colorScheme.primary).withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Round ${race.round}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            race.raceName,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            race.circuit?.circuitName ?? '',
            style: TextStyle(
              fontSize: 14,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${race.locality ?? ''}, ${race.country ?? ''}',
            style: TextStyle(
              fontSize: 13,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionSchedule extends StatelessWidget {
  final dynamic race;
  final ThemeData theme;

  const _SessionSchedule({required this.race, required this.theme});

  @override
  Widget build(BuildContext context) {
    final sessions = [
      if (race.firstPracticeDate != null)
        _SessionRow(
          name: 'Practice 1',
          date: race.firstPracticeDate,
          icon: Icons.play_arrow,
          theme: theme,
        ),
      if (race.secondPracticeDate != null)
        _SessionRow(
          name: 'Practice 2',
          date: race.secondPracticeDate,
          icon: Icons.play_arrow,
          theme: theme,
        ),
      if (race.thirdPracticeDate != null)
        _SessionRow(
          name: 'Practice 3',
          date: race.thirdPracticeDate,
          icon: Icons.play_arrow,
          theme: theme,
        ),
      if (race.qualifyingDate != null)
        _SessionRow(
          name: 'Qualifying',
          date: race.qualifyingDate,
          icon: Icons.timer,
          isHighlighted: true,
          theme: theme,
        ),
      if (race.date != null)
        _SessionRow(
          name: 'Race',
          date: race.date,
          icon: Icons.flag,
          isHighlighted: true,
          theme: theme,
        ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Icon(Icons.schedule, color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 10),
                Text(
                  'WEEKEND SCHEDULE',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, indent: 20, endIndent: 20),
          ...sessions,
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  final String name;
  final DateTime? date;
  final IconData icon;
  final bool isHighlighted;
  final ThemeData theme;

  const _SessionRow({
    required this.name,
    required this.date,
    required this.icon,
    this.isHighlighted = false,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isHighlighted ? theme.colorScheme.primary.withValues(alpha: 0.08) : null,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isHighlighted ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.6),
            size: 20,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (date != null)
                  Text(
                    '${_formatDate(date!)} at ${_formatTime(date!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
              ],
            ),
          ),
          if (isHighlighted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'KEY',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                  letterSpacing: 1,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _CountdownTimer extends StatefulWidget {
  final dynamic race;
  final ThemeData theme;

  const _CountdownTimer({required this.race, required this.theme});

  @override
  State<_CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<_CountdownTimer> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final race = widget.race;
    final target = race.firstPracticeDate ?? race.date;

    if (target == null) {
      return const SizedBox.shrink();
    }

    final diff = target.difference(DateTime.now());
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final minutes = diff.inMinutes % 60;
    final seconds = diff.inSeconds % 60;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.1),
            (theme.colorScheme.tertiary ?? theme.colorScheme.primary).withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Text(
            'RACE COUNTDOWN',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _CountdownBlock(value: days, label: 'DAYS'),
              _CountdownBlock(value: hours, label: 'HOURS'),
              _CountdownBlock(value: minutes, label: 'MINUTES'),
              _CountdownBlock(value: seconds, label: 'SECS'),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountdownBlock extends StatelessWidget {
  final int value;
  final String label;

  const _CountdownBlock({required this.value, required this.label});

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
            color: theme.colorScheme.primary,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _CircuitInfo extends StatelessWidget {
  final dynamic race;
  final ThemeData theme;

  const _CircuitInfo({required this.race, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.alt_route, color: theme.colorScheme.primary, size: 20),
              const SizedBox(width: 10),
              Text(
                'CIRCUIT INFO',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _InfoRow(
            label: 'Circuit',
            value: race.circuit?.circuitName ?? 'Unknown',
            theme: theme,
          ),
          _InfoRow(
            label: 'Location',
            value: '${race.locality ?? 'Unknown'}, ${race.country ?? 'Unknown'}',
            theme: theme,
          ),
          _InfoRow(
            label: 'First Grand Prix',
            value: race.circuit?.circuitId != null ? 'See details' : 'N/A',
            theme: theme,
          ),
          _InfoRow(
            label: 'Lap Record',
            value: 'Coming soon',
            theme: theme,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final ThemeData theme;

  const _InfoRow({required this.label, required this.value, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
