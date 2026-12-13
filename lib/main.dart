import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/competition_provider.dart';
import 'providers/settings_provider.dart';
import 'app/dragon_scouter_app.dart';
import 'providers/configuration_provider.dart';
import 'providers/draft_provider.dart';
import 'services/draft_service.dart';
import 'services/exclusion_service.dart';
import 'services/points_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ConfigurationProvider()..initialize(),
        ),
        ChangeNotifierProvider(
          create: (_) => DraftProvider(
            draftService: DraftService(
              pointsService: PointsService(),
              exclusionService: ExclusionService(),
            ),
          ),
        ),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..initialize()),
        ChangeNotifierProvider(
          create: (_) => CompetitionProvider()..initialize(),
        ),
      ],
      child: const DragonScouterApp(),
    ),
  );
}
