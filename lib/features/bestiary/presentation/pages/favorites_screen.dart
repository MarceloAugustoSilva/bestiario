// lib/features/bestiary/presentation/pages/favorites_screen.dart
//
// CORREÇÃO:
//  ✔ `List creatures` (sem tipo) → `List<Creature> creatures`.
//    Sem o tipo, o compilador não verifica o acesso a `.id`, `.name` etc.,
//    e o código falha silenciosamente em runtime.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/grimmoire_theme.dart';
import '../../../../core/widgets/grimmoire_card.dart';
import '../../../../core/widgets/parchment_background.dart';
import '../../domain/entities/creature.dart';
import '../providers/creature_provider.dart';
import 'details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Criaturas Favoritas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ParchmentBackground(
        child: SafeArea(
          child: Consumer<CreatureProvider>(
            builder: (ctx, provider, _) {
              final favorites = provider.favorites;

              if (favorites.isEmpty) {
                return const _EmptyFavorites();
              }

              return LayoutBuilder(
                builder: (_, constraints) {
                  final isDesktop = constraints.maxWidth > 720;

                  if (isDesktop) {
                    final crossCount =
                        (constraints.maxWidth / 320).floor().clamp(2, 4);
                    return GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossCount,
                        childAspectRatio: 2.6,
                        crossAxisSpacing: 4,
                        mainAxisSpacing: 4,
                      ),
                      itemCount: favorites.length,
                      itemBuilder: (_, i) =>
                          _buildCard(ctx, provider, favorites, i),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: favorites.length,
                    itemBuilder: (_, i) =>
                        _buildCard(ctx, provider, favorites, i),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    CreatureProvider provider,
    List<Creature> creatures, // FIX: era `List` sem tipo genérico
    int index,
  ) {
    final creature = creatures[index];
    return GrimmoireCard(
      creature: creature,
      horizontal: true,
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (_, animation, __) => FadeTransition(
              opacity: animation,
              child: DetailsScreen(
                creatures: List<Creature>.from(creatures),
                initialIndex: index,
              ),
            ),
            transitionDuration: const Duration(milliseconds: 350),
          ),
        );
      },
      onFavoriteTap: () => provider.toggleFavorite(creature.id),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.bookmark_border,
            size: 56,
            color: GrimmoireColors.parchmentDeep,
          ),
          const SizedBox(height: 16),
          Text(
            'Nenhuma criatura\nfoi consagrada ainda.',
            textAlign: TextAlign.center,
            style: GrimmoireTheme.bodyFont(
              fontSize: 16,
              color: GrimmoireColors.sepia,
              style: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Toque no marcador ✦ de qualquer criatura\npara adicioná-la aos seus favoritos.',
            textAlign: TextAlign.center,
            style: GrimmoireTheme.bodyFont(
              fontSize: 12,
              color: GrimmoireColors.sepia.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
