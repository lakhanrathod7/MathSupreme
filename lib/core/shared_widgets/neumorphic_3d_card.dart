import 'package:flutter/material.dart';

class Neumorphic3DCard extends StatelessWidget {
  final Color? baseColor;
  final List<Color>? gradientColors;
  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? height;
  final double? width;

  const Neumorphic3DCard({
    super.key,
    this.baseColor,
    this.gradientColors,
    required this.child,
    this.onTap,
    this.borderRadius = 20,
    this.padding,
    this.margin,
    this.height,
    this.width,
  });

  Color _lighten(Color color, double amount) {
    return Color.lerp(color, Colors.white, amount)!;
  }

  Color _darken(Color color, double amount) {
    return Color.lerp(color, Colors.black, amount)!;
  }

  @override
  Widget build(BuildContext context) {
    final base = baseColor ??
        (gradientColors != null && gradientColors!.isNotEmpty
            ? gradientColors!.first
            : const Color(0xFF7C3AED));

    final List<Color> colors = (gradientColors != null && gradientColors!.length == 3)
        ? gradientColors!
        : [
            _lighten(base, 0.16),
            base,
            _darken(base, 0.16),
          ];

    final radius = BorderRadius.circular(borderRadius);

    Widget cardContent = LayoutBuilder(
      builder: (context, constraints) {
        final hasBoundedHeight = constraints.hasBoundedHeight && constraints.maxHeight != double.infinity;

        return Stack(
          clipBehavior: Clip.antiAlias,
          alignment: Alignment.center,
          children: [
            // Glossy top highlight
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 35,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(0.35),
                        Colors.white.withOpacity(0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bright upper edge
            Positioned(
              top: 2,
              left: 8,
              right: 8,
              child: IgnorePointer(
                child: Container(
                  height: 1.5,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.0),
                        Colors.white.withOpacity(0.65),
                        Colors.white.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Inner border overlay
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      borderRadius - 2,
                    ),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.25),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
            ),

            // Main Content Child:
            // Bounded constraints (e.g. GridView cell) => Positioned.fill for full stretch / Column+Spacer support.
            // Unbounded constraints (e.g. Column/ListView) => Non-positioned child for natural stack sizing.
            if (hasBoundedHeight)
              Positioned.fill(
                child: Padding(
                  padding: padding ?? const EdgeInsets.all(4),
                  child: Align(
                    alignment: Alignment.center,
                    child: child,
                  ),
                ),
              )
            else
              Padding(
                padding: padding ?? const EdgeInsets.all(4),
                child: child,
              ),
          ],
        );
      },
    );

    if (height != null || width != null) {
      cardContent = SizedBox(width: width, height: height, child: cardContent);
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          // Soft colored glow
          BoxShadow(
            color: base.withOpacity(0.35),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),

          // Main floating shadow
          BoxShadow(
            color: _darken(base, 0.35).withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _lighten(base, 0.55),
              _lighten(base, 0.12),
              _darken(base, 0.25),
            ],
          ),
        ),

        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(borderRadius - 2),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius - 2),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: colors,
                  stops: const [0.0, 0.48, 1.0],
                ),
              ),

              child: cardContent,
            ),
          ),
        ),
      ),
    );
  }
}
