import 'package:flutter/material.dart';

/// Resolves driver and team image paths from the assets folder
class ImageResolver {
  // Transparent Formula 1 driver portraits, framed at the shoulders.
  static Widget heroPortrait(String id, String name) {
    if (id.startsWith('f2_'))
      return Image.asset('assets/images/$id.webp',
          width: 200,
          height: 200,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          semanticLabel: name);
    final key = id.toLowerCase().split('_').last;
    if (key == 'leclerc') {
      return Image.asset('assets/images/leclerc_hero.png',
          height: 197, semanticLabel: name);
    }
    const portraits = {
      'albon',
      'alonso',
      'antonelli',
      'bearman',
      'bortoleto',
      'bottas',
      'camara',
      'colapinto',
      'gasly',
      'hadjar',
      'hamilton',
      'hirakawa',
      'hulkenberg',
      'lawson',
      'lindblad',
      'norris',
      'ocon',
      'perez',
      'piastri',
      'russell',
      'sainz',
      'stroll',
      'tsunoda',
      'verstappen'
    };
    if (!portraits.contains(key))
      return SizedBox(
          width: 145,
          height: 170,
          child: Center(
              child: Text(name.split(' ').map((part) => part[0]).take(2).join(),
                  style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      fontSize: 76,
                      color: Colors.white38))));
    return Image.asset('assets/images/drivers/$key.webp',
        width: 216,
        height: 198,
        alignment: Alignment.topCenter,
        fit: BoxFit.cover,
        semanticLabel: name);
  }

  // Team name to asset path mapping
  static const Map<String, String> _teamImages = {
    'red_bull': 'assets/images/teams/red-bull-racing-f1-team-logo-2024-1.jpg',
    'red bull': 'assets/images/teams/red-bull-racing-f1-team-logo-2024-1.jpg',
    'mercedes': 'assets/images/teams/mercedes-f1-team-logo-silver-1.jpg',
    'ferrari': 'assets/images/teams/ferrari-f1-team-logo-official-1.jpg',
    'mclaren': 'assets/images/teams/mclaren-f1-team-logo-orange-1.jpg',
    'aston_martin': 'assets/images/teams/aston-martin-f1-team-logo-green-1.jpg',
    'aston martin': 'assets/images/teams/aston-martin-f1-team-logo-green-1.jpg',
    'alpine': 'assets/images/teams/alpine-f1-team-logo-blue-1.png',
    'williams': 'assets/images/teams/williams-racing-f1-team-logo-1.png',
    'haas': 'assets/images/teams/haas-f1-team-logo-1.jpg',
    'sauber': 'assets/images/teams/kick-sauber-f1-team-logo-2024-1.png',
    'kick sauber': 'assets/images/teams/kick-sauber-f1-team-logo-2024-1.png',
    'rb': 'assets/images/teams/rb-vcarb-f1-team-logo-2024-1.jpg',
    'vcarb': 'assets/images/teams/rb-vcarb-f1-team-logo-2024-1.jpg',
  };

  /// Get team image path from team name
  static String? teamAsset(String name) {
    final key = name.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    return const {
      'redbull': 'redbullracing',
      'redbullracing': 'redbullracing',
      'rb': 'racingbulls',
      'racingbulls': 'racingbulls',
      'haas': 'haasf1team',
      'haasf1team': 'haasf1team',
      'astonmartin': 'astonmartin',
      'mercedes': 'mercedes',
      'audi': 'audi',
      'cadillac': 'cadillac',
      'alpine': 'alpine',
      'williams': 'williams',
      'mclaren': 'mclaren',
      'ferrari': 'ferrari'
    }[key];
  }

  static String? getTeamImagePath(String teamName) {
    final logo = teamAsset(teamName);
    if (logo != null) return 'assets/images/teams/$logo.webp';
    final key = teamName.toLowerCase().trim().replaceAll(' ', '_');
    if (const {'mercedes', 'red_bull', 'ferrari', 'mclaren'}.contains(key))
      return 'assets/images/badge_$key.png';
    return _teamImages[key];
  }

  /// Get team image as AssetImage widget
  static Widget teamImage(String teamName,
      {double? width, double? height, BoxFit fit = BoxFit.contain}) {
    final path = getTeamImagePath(teamName);
    final fallback = SizedBox(
        width: width,
        height: height,
        child: FittedBox(child: Icon(Icons.flag_outlined)));
    if (path == null) return fallback;
    return Image.asset(
      path,
      filterQuality: FilterQuality.high,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return fallback;
      },
    );
  }
}
