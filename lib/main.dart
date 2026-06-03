import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'core/theme/grimmoire_theme.dart';
import 'features/bestiary/data/repositories/creature_repository_impl.dart';
import 'features/bestiary/domain/repositories/creature_repository.dart';
import 'features/bestiary/presentation/pages/home_screen.dart';
import 'features/bestiary/presentation/providers/creature_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const BestiarioApp());
}

class BestiarioApp extends StatelessWidget {
  const BestiarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<CreatureRepository>(
          create: (_) => CreatureRepositoryImpl(),
        ),
        ChangeNotifierProxyProvider<CreatureRepository, CreatureProvider>(
          create: (ctx) => CreatureProvider(ctx.read<CreatureRepository>()),
          update: (_, repo, previous) => previous ?? CreatureProvider(repo),
        ),
      ],
      child: MaterialApp(
        title: 'Bestiário Mágico',
        debugShowCheckedModeBanner: false,
        theme: GrimmoireTheme.theme,
        home: const HomeScreen(),
        routes: {
          '/home': (_) => const HomeScreen(),
        },
      ),
    );
  }
}
