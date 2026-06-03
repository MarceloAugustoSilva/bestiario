// lib/core/widgets/parchment_background.dart

import 'package:flutter/material.dart';
import '../theme/grimmoire_theme.dart';

/// Widget container que envolve qualquer conteúdo com uma textura de
/// pergaminho envelhecido. Usa degradê e padrão de ruído para simular
/// envelhecimento quando não há asset de textura disponível.
class ParchmentBackground extends StatelessWidget {
  final Widget child;

  /// Se verdadeiro, renderiza um padrão pintado de envelhecimento
  /// mesmo quando o asset de textura não está disponível — útil para
  /// ambientes de desenvolvimento.
  final bool showFallbackTexture;

  const ParchmentBackground({
    super.key,
    required this.child,
    this.showFallbackTexture = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // ── Camada 1: Cor base do pergaminho ──────────────────────
        Container(color: GrimmoireColors.parchment),

        // ── Camada 2: Textura de asset (se disponível) ────────────
        Positioned.fill(
          child: Image.asset(
            'assets/images/parchment_texture.png',
            fit: BoxFit.cover,
            opacity: const AlwaysStoppedAnimation(0.35),
            errorBuilder: (_, __, ___) {
              // Fallback: degradê pintado que imita envelhecimento
              if (!showFallbackTexture) return const SizedBox.shrink();
              return _ParchmentFallbackPainter();
            },
          ),
        ),

        // ── Camada 3: Bordas com vinheta / escurecimento ──────────
        Positioned.fill(child: _VignettePainter()),

        // ── Camada 4: Conteúdo ────────────────────────────────────
        child,
      ],
    );
  }
}

/// Pinta um degradê suave que imita manchas de envelhecimento do pergaminho.
class _ParchmentFallbackPainter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _ParchmentCustomPainter());
  }
}

class _ParchmentCustomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Manchas de envelhecimento nas bordas
    final paint = Paint()..blendMode = BlendMode.multiply;

    // Canto superior esquerdo — mais escuro
    paint.shader = RadialGradient(
      center: Alignment.topLeft,
      radius: 0.8,
      colors: [
        GrimmoireColors.parchmentDeep.withOpacity(0.4),
        Colors.transparent,
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Offset.zero & size, paint);

    // Canto inferior direito
    paint.shader = RadialGradient(
      center: Alignment.bottomRight,
      radius: 0.7,
      colors: [
        GrimmoireColors.parchmentDeep.withOpacity(0.3),
        Colors.transparent,
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Aplica uma vinheta escura nas bordas para dar profundidade à página.
class _VignettePainter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [
              Colors.transparent,
              GrimmoireColors.ink.withOpacity(0.08),
              GrimmoireColors.ink.withOpacity(0.18),
            ],
            stops: const [0.55, 0.80, 1.0],
          ),
        ),
      ),
    );
  }
}
