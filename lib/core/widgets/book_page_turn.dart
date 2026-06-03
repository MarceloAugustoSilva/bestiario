// lib/core/widgets/book_page_turn.dart
//
// Transição "passar a página" do grimório.
//
// Aplica uma rotação 3D que faz cada página fora do centro do PageView
// parecer levemente afastada do leitor, como se fosse uma folha de
// pergaminho em movimento. Uma sombra gradiente acompanha o eixo de
// rotação para reforçar a sensação de profundidade.

import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/grimmoire_theme.dart';

/// Envolve uma página dentro de um [PageView.builder] para aplicar
/// efeito de virar página.
///
/// - [pageController] : o controller do PageView pai.
/// - [index]          : índice desta página dentro do PageView.
/// - [child]          : conteúdo da página.
class BookPageTurn extends StatelessWidget {
  final PageController pageController;
  final int index;
  final Widget child;

  const BookPageTurn({
    super.key,
    required this.pageController,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pageController,
      builder: (_, __) {
        // Guarda contra acesso a `.page` antes do PageView ter dimensões.
        double delta = 0.0;
        if (pageController.hasClients &&
            pageController.position.haveDimensions) {
          delta = (pageController.page ?? index.toDouble()) - index;
        }

        // Convenção:
        //   delta == 0  → página centralizada (totalmente visível).
        //   delta  > 0  → página está à ESQUERDA do foco (saindo p/ trás).
        //   delta  < 0  → página está à DIREITA do foco (vindo p/ frente).
        final absDelta = delta.abs().clamp(0.0, 1.0);
        if (absDelta > 1.0) return const SizedBox.shrink();

        // ── Rotação 3D ────────────────────────────────────────────
        // Página à esquerda  (delta > 0) → eixo na borda DIREITA, rotação
        //                                    negativa: borda esquerda cai
        //                                    para trás.
        // Página à direita   (delta < 0) → eixo na borda ESQUERDA, rotação
        //                                    positiva: borda direita cai
        //                                    para trás.
        //
        // Fórmula compacta: angle = -delta * maxAngle.
        const double maxAngle = 0.4 * math.pi; // ~72°

        final angle = -delta.clamp(-1.0, 1.0).toDouble() * maxAngle;
        final pivotAlignment =
            delta > 0 ? Alignment.centerRight : Alignment.centerLeft;

        // ── Sombra de profundidade ────────────────────────────────
        // Escurece o lado da página que está virando para trás.
        // Página à esquerda  → sombra começa na BORDA ESQUERDA.
        // Página à direita   → sombra começa na BORDA DIREITA.
        final shadowOpacity = absDelta * 0.55;
        final shadowFrom =
            delta > 0 ? Alignment.centerLeft : Alignment.centerRight;
        final shadowTo =
            delta > 0 ? Alignment.centerRight : Alignment.centerLeft;

        // Sutil redução de escala — sensação de "afastar" no eixo Z.
        final scale = 1.0 - (absDelta * 0.06);

        return Transform(
          alignment: pivotAlignment,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0015) // perspectiva
            ..rotateY(angle)
            ..scale(scale),
          child: Stack(
            fit: StackFit.expand,
            children: [
              child,
              if (shadowOpacity > 0.01)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: shadowFrom,
                        end: shadowTo,
                        colors: [
                          GrimmoireColors.ink.withOpacity(shadowOpacity),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.55],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
