// lib/features/bestiary/presentation/pages/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/grimmoire_theme.dart';
import '../../../../core/widgets/grimmoire_card.dart';
import '../../../../core/widgets/parchment_background.dart';
import '../providers/creature_provider.dart';
import 'details_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CreatureProvider>().loadCreatures();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ─── Navegação ────────────────────────────────────────────────────

  void _openFavorites(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const FavoritesScreen()),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      drawer: _buildDrawer(context),
      body: ParchmentBackground(
        child: SafeArea(
          child: Column(
            children: [
              _SearchBar(controller: _searchCtrl),
              _CategoryChips(),
              Expanded(child: _CreatureListOrGrid()),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('Bestiário Mágico'),
      actions: [
        IconButton(
          tooltip: 'Favoritos',
          icon: const Icon(Icons.auto_stories),
          onPressed: () => _openFavorites(context),
        ),
      ],
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: ParchmentBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Grimório',
                  style: GrimmoireTheme.titleFont(
                    fontSize: 28,
                    color: GrimmoireColors.ink,
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.menu_book, color: GrimmoireColors.sepia),
                title: Text(
                  'Todas as Criaturas',
                  style: GrimmoireTheme.bodyFont(),
                ),
                onTap: () {
                  context.read<CreatureProvider>().clearCategoryFilter();
                  context.read<CreatureProvider>().clearSearch();
                  _searchCtrl.clear();
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.bookmark, color: GrimmoireColors.gold),
                title: Text(
                  'Favoritos',
                  style: GrimmoireTheme.bodyFont(),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _openFavorites(context);
                },
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Categorias',
                  style: GrimmoireTheme.bodyFont(
                    color: GrimmoireColors.sepia,
                    fontSize: 12,
                  ),
                ),
              ),
              Expanded(
                child: Consumer<CreatureProvider>(
                  builder: (_, provider, __) {
                    return ListView.builder(
                      itemCount: provider.categories.length,
                      itemBuilder: (_, i) {
                        final cat = provider.categories[i];
                        final selected = provider.selectedCategory == cat;
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: selected
                                ? GrimmoireColors.sepia
                                : GrimmoireColors.parchmentDeep,
                          ),
                          title: Text(
                            cat,
                            style: GrimmoireTheme.bodyFont(
                              color: selected
                                  ? GrimmoireColors.sepia
                                  : GrimmoireColors.inkLight,
                            ),
                          ),
                          selected: selected,
                          onTap: () {
                            context
                                .read<CreatureProvider>()
                                .selectCategory(selected ? null : cat);
                            Navigator.pop(context);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Campo de busca estilizado
// ──────────────────────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        controller: controller,
        onChanged: context.read<CreatureProvider>().setSearchQuery,
        style: GrimmoireTheme.bodyFont(),
        decoration: InputDecoration(
          hintText: '✦  Consultar o grimório…',
          prefixIcon: const Icon(Icons.search, color: GrimmoireColors.sepia, size: 20),
          suffixIcon: Consumer<CreatureProvider>(
            builder: (_, prov, __) => prov.searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close, size: 18, color: GrimmoireColors.sepia),
                    onPressed: () {
                      controller.clear();
                      prov.clearSearch();
                    },
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Chips de categoria (RF-04)
// ──────────────────────────────────────────────────────────────────────────────

class _CategoryChips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<CreatureProvider>(
      builder: (_, provider, __) {
        if (provider.categories.isEmpty) return const SizedBox(height: 8);
        return SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            children: [
              // Chip "Todas"
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  label: const Text('Todas'),
                  selected: provider.selectedCategory == null,
                  onSelected: (_) => provider.clearCategoryFilter(),
                ),
              ),
              // Chips por categoria
              for (final cat in provider.categories)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(cat),
                    selected: provider.selectedCategory == cat,
                    onSelected: (_) {
                      provider.selectCategory(
                        provider.selectedCategory == cat ? null : cat,
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Lista ou Grade de criaturas (responsiva)
// ──────────────────────────────────────────────────────────────────────────────

class _CreatureListOrGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<CreatureProvider>(
      builder: (ctx, provider, _) {
        if (provider.isLoading) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: GrimmoireColors.sepia),
                const SizedBox(height: 16),
                Text(
                  'Abrindo o grimório…',
                  style: GrimmoireTheme.bodyFont(color: GrimmoireColors.sepia),
                ),
              ],
            ),
          );
        }

        if (provider.loadState == CreatureLoadState.error) {
          return Center(
            child: Text(
              'Erro ao carregar as criaturas.\n${provider.errorMessage}',
              style: GrimmoireTheme.bodyFont(color: Colors.red.shade800),
              textAlign: TextAlign.center,
            ),
          );
        }

        if (provider.creatures.isEmpty) {
          return Center(
            child: Text(
              'Nenhuma criatura encontrada…',
              style: GrimmoireTheme.bodyFont(
                color: GrimmoireColors.sepia,
                style: FontStyle.italic,
              ),
            ),
          );
        }

        return LayoutBuilder(
          builder: (_, constraints) {
            final isDesktop = constraints.maxWidth > 720;

            if (isDesktop) {
              // Grid para Desktop
              final crossCount = (constraints.maxWidth / 320).floor().clamp(2, 4);
              return GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossCount,
                  childAspectRatio: 2.6,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: provider.creatures.length,
                itemBuilder: (_, i) => _buildCard(ctx, provider, i, horizontal: true),
              );
            }

            // ListView para Mobile
            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: provider.creatures.length,
              itemBuilder: (_, i) => _buildCard(ctx, provider, i, horizontal: true),
            );
          },
        );
      },
    );
  }

  Widget _buildCard(
    BuildContext context,
    CreatureProvider provider,
    int index, {
    required bool horizontal,
  }) {
    final creature = provider.creatures[index];
    return GrimmoireCard(
      creature: creature,
      horizontal: horizontal,
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (_, animation, __) => FadeTransition(
              opacity: animation,
              child: DetailsScreen(
                creatures: provider.creatures,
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
