// lib/core/widgets/grimmoire_card.dart

import 'package:flutter/material.dart';
import '../../features/bestiary/domain/entities/creature.dart';
import '../theme/grimmoire_theme.dart';
import 'rarity_indicator.dart';

/// Cartão estilizado como uma seção recortada de uma página antiga do grimório.
/// Exibe miniatura, nome, categoria e descrição resumida da criatura.
///
/// Adapta o layout conforme o espaço disponível via [LayoutBuilder].
class GrimmoireCard extends StatelessWidget {
  final Creature creature;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;

  /// Se verdadeiro, usa layout horizontal (thumbnail à esquerda).
  /// Determinado automaticamente pelo espaço disponível se nulo.
  final bool? horizontal;

  const GrimmoireCard({
    super.key,
    required this.creature,
    this.onTap,
    this.onFavoriteTap,
    this.horizontal,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useHorizontal = horizontal ?? constraints.maxWidth > 300;
        return _CardFrame(
          onTap: onTap,
          child: useHorizontal
              ? _HorizontalContent(creature: creature, onFavoriteTap: onFavoriteTap)
              : _VerticalContent(creature: creature, onFavoriteTap: onFavoriteTap),
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Frame decorativo
// ──────────────────────────────────────────────────────────────────────────────

class _CardFrame extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _CardFrame({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: GrimmoireColors.parchment,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: GrimmoireColors.parchmentDeep, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: GrimmoireColors.ink.withOpacity(0.2),
              offset: const Offset(2, 3),
              blurRadius: 6,
            ),
          ],
        ),
        child: Stack(
          children: [
            // Cantos decorativos
            ..._buildCornerDecorations(),
            // Conteúdo
            Padding(
              padding: const EdgeInsets.all(10),
              child: child,
            ),
          ],
        ),
      ),
    );
  }

  static List<Widget> _buildCornerDecorations() {
    return [
      _CornerDeco(alignment: Alignment.topLeft),
      _CornerDeco(alignment: Alignment.topRight, flipH: true),
      _CornerDeco(alignment: Alignment.bottomLeft, flipV: true),
      _CornerDeco(alignment: Alignment.bottomRight, flipH: true, flipV: true),
    ];
  }
}

class _CornerDeco extends StatelessWidget {
  final Alignment alignment;
  final bool flipH;
  final bool flipV;

  const _CornerDeco({
    required this.alignment,
    this.flipH = false,
    this.flipV = false,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Align(
        alignment: alignment,
        child: Transform(
          transform: Matrix4.identity()
            ..scale(flipH ? -1.0 : 1.0, flipV ? -1.0 : 1.0),
          alignment: Alignment.center,
          child: CustomPaint(
            size: const Size(18, 18),
            painter: _CornerPainter(),
          ),
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = GrimmoireColors.parchmentDeep
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Linhas em L
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(0, 0), paint);
    canvas.drawLine(Offset(0, 0), Offset(size.width * 0.5, 0), paint);

    // Ponto decorativo
    final dotPaint = Paint()
      ..color = GrimmoireColors.gold.withOpacity(0.5)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, 2, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ──────────────────────────────────────────────────────────────────────────────
// Layouts de conteúdo
// ──────────────────────────────────────────────────────────────────────────────

class _HorizontalContent extends StatelessWidget {
  final Creature creature;
  final VoidCallback? onFavoriteTap;

  const _HorizontalContent({required this.creature, this.onFavoriteTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Imagem
        _CreatureImage(imagePath: creature.imagePath, size: 72),
        const SizedBox(width: 12),

        // Texto
        Expanded(
          child: _CreatureInfo(creature: creature),
        ),

        // Favorito
        _FavoriteButton(isFavorite: creature.isFavorite, onTap: onFavoriteTap),
      ],
    );
  }
}

class _VerticalContent extends StatelessWidget {
  final Creature creature;
  final VoidCallback? onFavoriteTap;

  const _VerticalContent({required this.creature, this.onFavoriteTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(width: 28),
            _CreatureImage(imagePath: creature.imagePath, size: 60),
            _FavoriteButton(isFavorite: creature.isFavorite, onTap: onFavoriteTap),
          ],
        ),
        const SizedBox(height: 8),
        _CreatureInfo(creature: creature),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Blocos comuns
// ──────────────────────────────────────────────────────────────────────────────

class _CreatureImage extends StatelessWidget {
  final String imagePath;
  final double size;

  const _CreatureImage({required this.imagePath, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: GrimmoireColors.parchmentDark,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: GrimmoireColors.parchmentDeep),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _PlaceholderIllustration(size: size),
      ),
    );
  }
}

class _PlaceholderIllustration extends StatelessWidget {
  final double size;
  const _PlaceholderIllustration({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: GrimmoireColors.parchmentDark,
      child: Center(
        child: Icon(
          Icons.auto_awesome_mosaic,
          size: size * 0.45,
          color: GrimmoireColors.parchmentDeep,
        ),
      ),
    );
  }
}

class _CreatureInfo extends StatelessWidget {
  final Creature creature;
  const _CreatureInfo({required this.creature});

  @override
  Widget build(BuildContext context) {
    // Descrição truncada para o card
    final shortDesc = creature.description.length > 90
        ? '${creature.description.substring(0, 90)}…'
        : creature.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nome
        Text(
          creature.name,
          style: GrimmoireTheme.titleFont(fontSize: 16, color: GrimmoireColors.ink),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),

        // Categoria
        Text(
          creature.category.toUpperCase(),
          style: GrimmoireTheme.bodyFont(
            fontSize: 10,
            color: GrimmoireColors.sepia,
          ),
        ),
        const SizedBox(height: 4),

        // Raridade
        RarityIndicator(rarity: creature.rarity, compact: true),
        const SizedBox(height: 6),

        // Descrição curta
        Text(
          shortDesc,
          style: GrimmoireTheme.bodyFont(
            fontSize: 11,
            color: GrimmoireColors.inkLight,
            style: FontStyle.italic,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback? onTap;

  const _FavoriteButton({required this.isFavorite, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          isFavorite ? Icons.bookmark : Icons.bookmark_border,
          size: 20,
          color: isFavorite ? GrimmoireColors.gold : GrimmoireColors.parchmentDeep,
        ),
      ),
    );
  }
}
