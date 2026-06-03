// lib/core/widgets/rarity_indicator.dart

import 'package:flutter/material.dart';
import '../theme/grimmoire_theme.dart';

/// Dados visuais associados a cada nível de raridade.
class _RarityData {
  final Color color;
  final String label;
  final int stars;
  final IconData icon;

  const _RarityData({
    required this.color,
    required this.label,
    required this.stars,
    required this.icon,
  });
}

/// Mapeia strings de raridade para sua apresentação visual.
Map<String, _RarityData> _rarityMap = {
  'Comum': _RarityData(
    color: GrimmoireColors.rarityCommon,
    label: 'Comum',
    stars: 1,
    icon: Icons.circle_outlined,
  ),
  'Incomum': _RarityData(
    color: GrimmoireColors.rarityUncommon,
    label: 'Incomum',
    stars: 2,
    icon: Icons.auto_awesome_outlined,
  ),
  'Raro': _RarityData(
    color: GrimmoireColors.rarityRare,
    label: 'Raro',
    stars: 3,
    icon: Icons.star_border_rounded,
  ),
  'Épico': _RarityData(
    color: GrimmoireColors.rarityEpic,
    label: 'Épico',
    stars: 4,
    icon: Icons.star_rounded,
  ),
  'Lendário': _RarityData(
    color: GrimmoireColors.rarityLegendary,
    label: 'Lendário',
    stars: 5,
    icon: Icons.auto_awesome,
  ),
};

/// Exibe a raridade de uma criatura com cor e ícones estilizados
/// dentro da paleta do Grimório.
///
/// Em modo [compact], mostra apenas o badge colorido com o texto.
/// Em modo completo, exibe também os ícones de "estrelas" alquímicas.
class RarityIndicator extends StatelessWidget {
  final String rarity;
  final bool compact;

  const RarityIndicator({
    super.key,
    required this.rarity,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final data = _rarityMap[rarity] ??
        _RarityData(
          color: GrimmoireColors.rarityCommon,
          label: rarity,
          stars: 1,
          icon: Icons.circle_outlined,
        );

    if (compact) return _CompactBadge(data: data);
    return _FullIndicator(data: data);
  }
}

class _CompactBadge extends StatelessWidget {
  final _RarityData data;
  const _CompactBadge({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: data.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: data.color.withOpacity(0.5)),
      ),
      child: Text(
        data.label,
        style: GrimmoireTheme.bodyFont(
          fontSize: 10,
          color: data.color,
        ),
      ),
    );
  }
}

class _FullIndicator extends StatelessWidget {
  final _RarityData data;
  const _FullIndicator({required this.data});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Ícones-estrela de raridade
        for (int i = 0; i < data.stars; i++)
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Icon(data.icon, size: 14, color: data.color),
          ),
        const SizedBox(width: 6),
        // Badge com nome da raridade
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: data.color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: data.color.withOpacity(0.5)),
          ),
          child: Text(
            data.label,
            style: GrimmoireTheme.bodyFont(
              fontSize: 12,
              color: data.color,
            ),
          ),
        ),
      ],
    );
  }
}
