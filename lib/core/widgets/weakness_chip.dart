// lib/core/widgets/weakness_chip.dart
//
// Componente que exibe uma fraqueza da criatura como um "selo" estilizado
// de pergaminho, com ícone temático e cor associada. Os ícones são
// selecionados a partir de palavras-chave no nome da fraqueza
// (ex: "Prata", "Fogo", "Lua Nova", "Acônito"...).

import 'package:flutter/material.dart';
import '../theme/grimmoire_theme.dart';

/// Metadados visuais de uma fraqueza (ícone + cor).
class _WeaknessVisual {
  final IconData icon;
  final Color color;
  const _WeaknessVisual(this.icon, this.color);
}

/// Resolve o visual a partir de palavras-chave no nome da fraqueza.
/// Caso nenhuma palavra-chave corresponda, retorna um ícone genérico.
_WeaknessVisual _resolveVisual(String weakness) {
  final w = weakness.toLowerCase();

  // ── Materiais & metais ──────────────────────────────────────────
  if (w.contains('prata')) {
    return const _WeaknessVisual(Icons.shield_moon, Color(0xFFB0B7C3));
  }
  if (w.contains('ouro')) {
    return const _WeaknessVisual(Icons.workspace_premium, Color(0xFFD4AF37));
  }
  if (w.contains('ferro')) {
    return const _WeaknessVisual(Icons.hardware, Color(0xFF5B6770));
  }

  // ── Elementos ───────────────────────────────────────────────────
  if (w.contains('fogo') || w.contains('chama')) {
    return const _WeaknessVisual(
        Icons.local_fire_department, Color(0xFFC0392B));
  }
  if (w.contains('gelo') || w.contains('frio')) {
    return const _WeaknessVisual(Icons.ac_unit, Color(0xFF4A90B5));
  }
  if (w.contains('água') || w.contains('agua')) {
    return const _WeaknessVisual(Icons.water_drop, Color(0xFF3E7CAB));
  }
  if (w.contains('vento') || w.contains('tempestad')) {
    return const _WeaknessVisual(Icons.air, Color(0xFF7A8E9B));
  }

  // ── Astros & tempo ──────────────────────────────────────────────
  if (w.contains('sol') || w.contains('luz solar') || w.contains('dia')) {
    return const _WeaknessVisual(Icons.wb_sunny, Color(0xFFC78A1F));
  }
  if (w.contains('lua nova')) {
    return const _WeaknessVisual(Icons.brightness_2, Color(0xFF2C3E50));
  }
  if (w.contains('lua') || w.contains('noite')) {
    return const _WeaknessVisual(Icons.nightlight_round, Color(0xFF34495E));
  }
  if (w.contains('sombra')) {
    return const _WeaknessVisual(Icons.dark_mode, Color(0xFF2C2C2C));
  }

  // ── Armas ───────────────────────────────────────────────────────
  if (w.contains('lança') || w.contains('lanca')) {
    return const _WeaknessVisual(Icons.bolt, Color(0xFF8C6010));
  }
  if (w.contains('flecha')) {
    return const _WeaknessVisual(Icons.arrow_outward, Color(0xFF6B4423));
  }
  if (w.contains('lâmina') || w.contains('lamina') || w.contains('espada')) {
    return const _WeaknessVisual(Icons.colorize, Color(0xFF7A6E5C));
  }
  if (w.contains('corda')) {
    return const _WeaknessVisual(Icons.link, Color(0xFF8B6F47));
  }

  // ── Magia & sagrado ─────────────────────────────────────────────
  if (w.contains('magia negra')) {
    return const _WeaknessVisual(Icons.dangerous, Color(0xFF4A1A4A));
  }
  if (w.contains('encantamento') ||
      w.contains('encantad') ||
      w.contains('magia')) {
    return const _WeaknessVisual(Icons.auto_fix_high, Color(0xFF6B2E8C));
  }
  if (w.contains('benta') || w.contains('bento') || w.contains('sagrad')) {
    return const _WeaknessVisual(Icons.church, Color(0xFFC9A23E));
  }
  if (w.contains('sino')) {
    return const _WeaknessVisual(Icons.notifications_active, Color(0xFFA67C2D));
  }

  // ── Som & visão ─────────────────────────────────────────────────
  if (w.contains('música') || w.contains('musica') || w.contains('canto')) {
    return const _WeaknessVisual(Icons.music_note, Color(0xFF3A6E8C));
  }
  if (w.contains('espelho') || w.contains('reflexo')) {
    return const _WeaknessVisual(Icons.flip, Color(0xFF6E8C9E));
  }
  if (w.contains('cera')) {
    return const _WeaknessVisual(Icons.spa, Color(0xFFD4B872));
  }

  // ── Animais & natureza ──────────────────────────────────────────
  if (w.contains('galo')) {
    return const _WeaknessVisual(Icons.pets, Color(0xFFC0392B));
  }
  if (w.contains('doninh')) {
    return const _WeaknessVisual(Icons.pets, Color(0xFF8B6F47));
  }
  if (w.contains('cavalo')) {
    return const _WeaknessVisual(Icons.pets, Color(0xFF6B4423));
  }
  if (w.contains('acônito') || w.contains('aconito') || w.contains('erva')) {
    return const _WeaknessVisual(Icons.local_florist, Color(0xFF4E6B3C));
  }

  // ── Conceitos abstratos ─────────────────────────────────────────
  if (w.contains('impureza') || w.contains('mentira') || w.contains('engano')) {
    return const _WeaknessVisual(Icons.report_gmailerrorred, Color(0xFF6E2F2F));
  }
  if (w.contains('caos')) {
    return const _WeaknessVisual(Icons.scatter_plot, Color(0xFF7A2E5C));
  }
  if (w.contains('antiga') || w.contains('antigo')) {
    return const _WeaknessVisual(Icons.history_edu, Color(0xFF6B4423));
  }
  if (w.contains('peso')) {
    return const _WeaknessVisual(Icons.fitness_center, Color(0xFF5B6770));
  }
  if (w.contains('fumaça') || w.contains('fumaca')) {
    return const _WeaknessVisual(Icons.cloud, Color(0xFF6E6E6E));
  }

  // Fallback
  return const _WeaknessVisual(Icons.warning_amber_rounded,
      GrimmoireColors.sepia);
}

/// Chip que exibe uma fraqueza com ícone temático e cor associada,
/// estilizado como um pequeno selo de pergaminho.
class WeaknessChip extends StatelessWidget {
  final String label;

  const WeaknessChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final visual = _resolveVisual(label);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: visual.color.withOpacity(0.10),
        border: Border.all(color: visual.color.withOpacity(0.55), width: 1),
        borderRadius: BorderRadius.circular(3),
        boxShadow: [
          BoxShadow(
            color: GrimmoireColors.ink.withOpacity(0.08),
            blurRadius: 2,
            offset: const Offset(1, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(visual.icon, size: 14, color: visual.color),
          const SizedBox(width: 6),
          Text(
            label,
            style: GrimmoireTheme.bodyFont(
              fontSize: 12,
              color: visual.color,
            ),
          ),
        ],
      ),
    );
  }
}
