// lib/features/bestiary/presentation/pages/details_screen.dart
//
// v2 — Modelo de páginas do bestiário.
//
// Cada criatura ocupa uma página completa do grimório, com:
//   - Título e categoria
//   - Ilustração emoldurada
//   - Indicador de raridade
//   - Bloco de descrição
//   - Habitat (com ícone)
//   - Lista de fraquezas como chips temáticos
//   - Numeração da página em algarismos romanos
//
// A navegação entre criaturas usa um PageView com efeito "passar a
// página" (ver BookPageTurn).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/grimmoire_theme.dart';
import '../../../../core/widgets/book_page_turn.dart';
import '../../../../core/widgets/parchment_background.dart';
import '../../../../core/widgets/rarity_indicator.dart';
import '../../../../core/widgets/weakness_chip.dart';
import '../../domain/entities/creature.dart';
import '../providers/creature_provider.dart';

class DetailsScreen extends StatefulWidget {
  final List<Creature> creatures;
  final int initialIndex;

  const DetailsScreen({
    super.key,
    required this.creatures,
    required this.initialIndex,
  });

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Creature get _currentCreature => widget.creatures[_currentIndex];

  Future<void> _handleFavorite() async {
    await context.read<CreatureProvider>().toggleFavorite(_currentCreature.id);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.creatures.length,
        onPageChanged: (i) => setState(() => _currentIndex = i),
        itemBuilder: (_, index) {
          return BookPageTurn(
            pageController: _pageController,
            index: index,
            child: _CreaturePage(
              creature: widget.creatures[index],
              pageNumber: index + 1,
              totalPages: widget.creatures.length,
            ),
          );
        },
      ),
    );
  }

  AppBar _buildAppBar() {
    final provider = context.read<CreatureProvider>();
    final updatedCreature = provider.creatures.firstWhere(
      (c) => c.id == _currentCreature.id,
      orElse: () => _currentCreature,
    );

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Text(
          _currentCreature.name,
          key: ValueKey(_currentIndex),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            tooltip: updatedCreature.isFavorite
                ? 'Remover dos favoritos'
                : 'Adicionar aos favoritos',
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                updatedCreature.isFavorite
                    ? Icons.bookmark
                    : Icons.bookmark_border,
                key: ValueKey(updatedCreature.isFavorite),
                color: updatedCreature.isFavorite
                    ? GrimmoireColors.goldLight
                    : GrimmoireColors.parchment,
                size: 22,
              ),
            ),
            onPressed: _handleFavorite,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Página completa de uma criatura
// ─────────────────────────────────────────────────────────────────────────────

class _CreaturePage extends StatelessWidget {
  final Creature creature;
  final int pageNumber;
  final int totalPages;

  const _CreaturePage({
    required this.creature,
    required this.pageNumber,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return ParchmentBackground(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (_, constraints) {
            final isWide = constraints.maxWidth > 700;
            return isWide
                ? _WideLayout(
                    creature: creature,
                    pageNumber: pageNumber,
                    totalPages: totalPages,
                  )
                : _NarrowLayout(
                    creature: creature,
                    pageNumber: pageNumber,
                    totalPages: totalPages,
                  );
          },
        ),
      ),
    );
  }
}

// ── Layout Estreito (Mobile portrait) ────────────────────────────────────────

class _NarrowLayout extends StatelessWidget {
  final Creature creature;
  final int pageNumber;
  final int totalPages;

  const _NarrowLayout({
    required this.creature,
    required this.pageNumber,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 8),
          _PageHeaderFlourish(),
          const SizedBox(height: 8),
          _CreatureTitle(name: creature.name),
          const SizedBox(height: 2),
          _CategorySubtitle(category: creature.category),
          const SizedBox(height: 18),
          _CreatureIllustration(imagePath: creature.imagePath, size: 200),
          const SizedBox(height: 14),
          const _OrnamentalDivider(),
          const SizedBox(height: 12),
          _RarityRow(rarity: creature.rarity),
          const SizedBox(height: 18),
          _DescriptionSection(description: creature.description),
          const SizedBox(height: 18),
          _HabitatRow(habitat: creature.habitat),
          const SizedBox(height: 18),
          _WeaknessesSection(weaknesses: creature.weaknesses),
          const SizedBox(height: 22),
          _PageFooter(pageNumber: pageNumber, totalPages: totalPages),
        ],
      ),
    );
  }
}

// ── Layout Largo (Tablet / desktop landscape) ────────────────────────────────

class _WideLayout extends StatelessWidget {
  final Creature creature;
  final int pageNumber;
  final int totalPages;

  const _WideLayout({
    required this.creature,
    required this.pageNumber,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Coluna esquerda ────────────────────────────────
                Flexible(
                  flex: 2,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 48),
                      _CreatureIllustration(
                          imagePath: creature.imagePath, size: 260),
                      const SizedBox(height: 16),
                      _RarityRow(rarity: creature.rarity),
                      const SizedBox(height: 14),
                      _HabitatRow(habitat: creature.habitat),
                    ],
                  ),
                ),

                // ── Divisor vertical ───────────────────────────────
                Container(
                  width: 1,
                  height: double.infinity,
                  color: GrimmoireColors.parchmentDeep,
                  margin: const EdgeInsets.symmetric(
                      vertical: 24, horizontal: 32),
                ),

                // ── Coluna direita ─────────────────────────────────
                Flexible(
                  flex: 3,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 32),
                        _PageHeaderFlourish(),
                        const SizedBox(height: 8),
                        _CreatureTitle(
                            name: creature.name, align: TextAlign.left),
                        const SizedBox(height: 2),
                        _CategorySubtitle(category: creature.category),
                        const _OrnamentalDivider(),
                        const SizedBox(height: 12),
                        _DescriptionSection(description: creature.description),
                        const SizedBox(height: 20),
                        _WeaknessesSection(weaknesses: creature.weaknesses),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _PageFooter(pageNumber: pageNumber, totalPages: totalPages),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Blocos de UI
// ─────────────────────────────────────────────────────────────────────────────

class _PageHeaderFlourish extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.brightness_1,
            size: 4, color: GrimmoireColors.parchmentDeep.withOpacity(0.7)),
        const SizedBox(width: 6),
        Icon(Icons.brightness_1,
            size: 6, color: GrimmoireColors.gold.withOpacity(0.6)),
        const SizedBox(width: 6),
        Icon(Icons.auto_awesome,
            size: 16, color: GrimmoireColors.gold.withOpacity(0.85)),
        const SizedBox(width: 6),
        Icon(Icons.brightness_1,
            size: 6, color: GrimmoireColors.gold.withOpacity(0.6)),
        const SizedBox(width: 6),
        Icon(Icons.brightness_1,
            size: 4, color: GrimmoireColors.parchmentDeep.withOpacity(0.7)),
      ],
    );
  }
}

class _CreatureTitle extends StatelessWidget {
  final String name;
  final TextAlign align;

  const _CreatureTitle({required this.name, this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) {
    return Text(
      name,
      textAlign: align,
      style: GrimmoireTheme.titleFont(fontSize: 32, color: GrimmoireColors.ink),
    );
  }
}

class _CategorySubtitle extends StatelessWidget {
  final String category;
  const _CategorySubtitle({required this.category});

  @override
  Widget build(BuildContext context) {
    return Text(
      '— ${category.toUpperCase()} —',
      textAlign: TextAlign.center,
      style: GrimmoireTheme.bodyFont(
        fontSize: 11,
        color: GrimmoireColors.sepia,
      ),
    );
  }
}

class _OrnamentalDivider extends StatelessWidget {
  const _OrnamentalDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Expanded(child: Divider(color: GrimmoireColors.parchmentDeep)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              Icons.auto_awesome,
              size: 14,
              color: GrimmoireColors.gold.withOpacity(0.7),
            ),
          ),
          const Expanded(child: Divider(color: GrimmoireColors.parchmentDeep)),
        ],
      ),
    );
  }
}

class _CreatureIllustration extends StatelessWidget {
  final String imagePath;
  final double size;

  const _CreatureIllustration(
      {required this.imagePath, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: GrimmoireColors.parchmentDark,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: GrimmoireColors.parchmentDeep, width: 2),
        boxShadow: [
          BoxShadow(
            color: GrimmoireColors.ink.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(3, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _IllustrationPlaceholder(size: size),
      ),
    );
  }
}

class _IllustrationPlaceholder extends StatelessWidget {
  final double size;
  const _IllustrationPlaceholder({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: GrimmoireColors.parchmentDark,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.draw_outlined,
              size: size * 0.35,
              color: GrimmoireColors.parchmentDeep,
            ),
            const SizedBox(height: 8),
            Text(
              'Ilustração\na ser revelada',
              textAlign: TextAlign.center,
              style: GrimmoireTheme.bodyFont(
                fontSize: 11,
                color: GrimmoireColors.parchmentDeep,
                style: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RarityRow extends StatelessWidget {
  final String rarity;
  const _RarityRow({required this.rarity});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Raridade: ',
          style: GrimmoireTheme.bodyFont(
            fontSize: 12,
            color: GrimmoireColors.sepia,
          ),
        ),
        RarityIndicator(rarity: rarity),
      ],
    );
  }
}

class _DescriptionSection extends StatelessWidget {
  final String description;
  const _DescriptionSection({required this.description});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
            title: 'Descrição', icon: Icons.description_outlined),
        const SizedBox(height: 8),
        // Primeira letra estilizada (capitular)
        _DropCapText(text: description),
      ],
    );
  }
}

/// Texto com a primeira letra grande e ornamentada (capitular medieval).
class _DropCapText extends StatelessWidget {
  final String text;
  const _DropCapText({required this.text});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) {
      return const SizedBox.shrink();
    }
    // Usa substring para evitar problemas com Characters.toString() — todas
    // as descrições começam com letra latina simples.
    final firstLetter = text.substring(0, 1);
    final rest = text.substring(1);

    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: firstLetter,
            style: GrimmoireTheme.titleFont(
              fontSize: 36,
              color: GrimmoireColors.sepia,
            ),
          ),
          TextSpan(
            text: rest,
            style: GrimmoireTheme.bodyFont(
              fontSize: 14,
              color: GrimmoireColors.inkLight,
              style: FontStyle.italic,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.justify,
    );
  }
}

class _HabitatRow extends StatelessWidget {
  final String habitat;
  const _HabitatRow({required this.habitat});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
            title: 'Habitat', icon: Icons.location_on_outlined),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: GrimmoireColors.parchmentDark.withOpacity(0.4),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: GrimmoireColors.parchmentDeep.withOpacity(0.6),
            ),
          ),
          child: Text(
            habitat,
            style: GrimmoireTheme.bodyFont(
              fontSize: 13,
              color: GrimmoireColors.inkLight,
              style: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}

class _WeaknessesSection extends StatelessWidget {
  final List<String> weaknesses;
  const _WeaknessesSection({required this.weaknesses});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
            title: 'Fraquezas Conhecidas', icon: Icons.gpp_bad_outlined),
        const SizedBox(height: 8),
        if (weaknesses.isEmpty)
          Text(
            'Nenhuma fraqueza foi documentada.',
            style: GrimmoireTheme.bodyFont(
              fontSize: 12,
              color: GrimmoireColors.sepia.withOpacity(0.7),
              style: FontStyle.italic,
            ),
          )
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: weaknesses.map((w) => WeaknessChip(label: w)).toList(),
          ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: GrimmoireColors.sepia),
        const SizedBox(width: 6),
        Text(
          title,
          style: GrimmoireTheme.titleFont(
            fontSize: 14,
            color: GrimmoireColors.sepia,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Rodapé da página (número em algarismos romanos)
// ─────────────────────────────────────────────────────────────────────────────

class _PageFooter extends StatelessWidget {
  final int pageNumber;
  final int totalPages;

  const _PageFooter({required this.pageNumber, required this.totalPages});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 1,
                  color: GrimmoireColors.parchmentDeep.withOpacity(0.6),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '— ${_toRoman(pageNumber)} de ${_toRoman(totalPages)} —',
                  style: GrimmoireTheme.bodyFont(
                    fontSize: 12,
                    color: GrimmoireColors.sepia,
                    style: FontStyle.italic,
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  color: GrimmoireColors.parchmentDeep.withOpacity(0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Vire a página para conhecer mais',
            style: GrimmoireTheme.bodyFont(
              fontSize: 10,
              color: GrimmoireColors.sepia.withOpacity(0.6),
              style: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

/// Converte um inteiro positivo (1–3999) em algarismo romano.
String _toRoman(int n) {
  if (n <= 0 || n >= 4000) return n.toString();
  const values = [
    1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1,
  ];
  const symbols = [
    'M', 'CM', 'D', 'CD', 'C', 'XC', 'L', 'XL', 'X', 'IX', 'V', 'IV', 'I',
  ];
  final buffer = StringBuffer();
  var remaining = n;
  for (var i = 0; i < values.length; i++) {
    while (remaining >= values[i]) {
      buffer.write(symbols[i]);
      remaining -= values[i];
    }
  }
  return buffer.toString();
}
