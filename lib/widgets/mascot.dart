import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A short hop on success or a reassuring tilt on a miss.
class Mascot extends StatelessWidget {
  const Mascot({super.key, required this.happy, this.celebrate = false});
  final bool happy;
  final bool celebrate;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final size = celebrate ? 132.0 : 52.0;
    return TweenAnimationBuilder<double>(
        duration: Duration(
            milliseconds: still
                ? 0
                : celebrate
                    ? 1100
                    : 540),
        tween: Tween(begin: 0, end: 1),
        child: Image.asset('assets/moji.png', width: size, excludeFromSemantics: true),
        builder: (context, t, child) {
          final wave = still ? 0.0 : math.sin(t * math.pi * 2) * (1 - t);
          return Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
            Transform.translate(
                offset: Offset(0, happy ? -wave.abs() * size * .24 : 0),
                child: Transform.rotate(angle: wave * (happy ? 0.17 : 0.35), child: child)),
            if (celebrate)
              for (int i = 0; i < 10; i++)
                Transform.translate(
                    offset: Offset(math.cos(i * .628), math.sin(i * .628)) * (45 + 32 * t),
                    child: Transform.rotate(
                        angle: i + t * 3,
                        child: Icon(i.isEven ? Icons.star_rounded : Icons.circle,
                            size: i.isEven ? 19 : 8,
                            color: const [Color(0xffffae42), Color(0xff8171da), Color(0xffee775f)][i % 3]))),
          ]);
        });
  }
}
