import 'package:flutter/material.dart';

/// Resolves driver and team image paths from the assets folder
class ImageResolver {
  // Transparent Formula 1 driver portraits, framed at the shoulders.
  static Widget heroPortrait(String id, String name) {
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
      return SizedBox(width:145,height:170,child:Center(child:Text(name.split(' ').map((part)=>part[0]).take(2).join(),style:const TextStyle(fontWeight:FontWeight.w900,fontStyle:FontStyle.italic,fontSize:76,color:Colors.white38))));
    return Image.asset('assets/images/drivers/$key.webp',
        width: 216,
        height: 198,
        alignment: Alignment.topCenter,
        fit: BoxFit.cover,
        semanticLabel: name);
  }

  // Driver ID to asset path mapping
  static const Map<String, String> _driverImages = {
    'max_verstappen':
        'assets/images/drivers/max-verstappen-f1-driver-portrait-offici-1.jpg',
    'sergio_perez':
        'assets/images/drivers/sergio-perez-red-bull-racing-f1-driver-1.jpg',
    'lewis_hamilton':
        'assets/images/drivers/lewis-hamilton-f1-driver-official-portra-1.jpg',
    'george_russell':
        'assets/images/drivers/george-russell-mercedes-f1-driver-portra-1.png',
    'charles_leclerc':
        'assets/images/drivers/charles-leclerc-ferrari-f1-driver-portra-1.jpg',
    'carlos_sainz':
        'assets/images/drivers/carlos-sainz-ferrari-f1-driver-portrait-1.jpg',
    'lando_norris':
        'assets/images/drivers/lando-norris-mclaren-f1-driver-portrait-1.jpg',
    'oscar_piastri':
        'assets/images/drivers/oscar-piastri-mclaren-f1-driver-2024-1.jpg',
    'fernando_alonso':
        'assets/images/drivers/fernando-alonso-aston-martin-f1-driver-1.jpg',
    'lance_stroll':
        'assets/images/drivers/lance-stroll-aston-martin-f1-driver-1.jpg',
    'pierre_gasly':
        'assets/images/drivers/pierre-gasly-alpine-f1-driver-2024-1.jpg',
    'esteban_ocon': 'assets/images/drivers/esteban-ocon-alpine-f1-driver-1.jpg',
    'nico_hulkenberg':
        'assets/images/drivers/nico-hulkenberg-haas-f1-driver-2024-1.jpg',
    'oliver_bearman':
        'assets/images/drivers/oliver-bearman-haas-f1-driver-2024-1.webp',
    'alex_albon': 'assets/images/drivers/alex-albon-williams-f1-driver-1.webp',
    'logan_sargeant':
        'assets/images/drivers/logan-sargeant-williams-f1-driver-1.jpg',
    'valtteri_bottas':
        'assets/images/drivers/valtteri-bottas-kick-sauber-f1-driver-1.webp',
    'yuki_tsunoda': 'assets/images/placeholders/driver_placeholder.png',
    'daniel_ricciardo': 'assets/images/placeholders/driver_placeholder.png',
    'zhou_guanyu': 'assets/images/placeholders/driver_placeholder.png',
  };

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

  static const String _defaultDriver =
      'assets/images/placeholders/driver_placeholder.png';
  static const String _defaultTeam =
      'assets/images/placeholders/team_placeholder.png';

  /// Get driver image path from driver ID (e.g., "max_verstappen" or "Max Verstappen")
  static String getDriverImagePath(String driverId) {
    final key = driverId.toLowerCase().trim().replaceAll(' ', '_');
    return _driverImages[key] ?? _defaultDriver;
  }

  /// Get team image path from team name
  static String getTeamImagePath(String teamName) {
    final key = teamName.toLowerCase().trim().replaceAll(' ', '_');
    if (const {'mercedes', 'red_bull', 'ferrari', 'mclaren'}.contains(key))
      return 'assets/images/badge_$key.png';
    return _teamImages[key] ?? _defaultTeam;
  }

  /// Get driver image as AssetImage widget
  static Image driverImage(String driverId,
      {double? width, double? height, BoxFit fit = BoxFit.cover}) {
    return Image.asset(
      getDriverImagePath(driverId),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Image.asset(_defaultDriver,
            width: width, height: height, fit: fit);
      },
    );
  }

  /// Get team image as AssetImage widget
  static Image teamImage(String teamName,
      {double? width, double? height, BoxFit fit = BoxFit.contain}) {
    return Image.asset(
      getTeamImagePath(teamName),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Image.asset(_defaultTeam,
            width: width, height: height, fit: fit);
      },
    );
  }
}
