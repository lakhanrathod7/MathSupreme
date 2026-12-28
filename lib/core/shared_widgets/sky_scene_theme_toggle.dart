import 'package:flutter/material.dart';

class SkySceneThemeToggle extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onToggle;

  const SkySceneThemeToggle({
    super.key,
    required this.isDarkMode,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
        width: 62,
        height: 30,
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: isDarkMode
                ? const [Color(0xFF0B1329), Color(0xFF1B2A4E)] // Night Starry Sky
                : const [Color(0xFF70C3F7), Color(0xFFBCE3FE)], // Day Sky with Clouds
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          border: Border.all(
            color: isDarkMode
                ? Colors.white.withOpacity(0.2)
                : const Color(0xFF7DD3FC),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isDarkMode
                  ? const Color(0xFF1B2A4E).withOpacity(0.6)
                  : const Color(0xFF38BDF8).withOpacity(0.35),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background Star / Cloud Accents
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: isDarkMode
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: const [
                          Padding(
                            padding: EdgeInsets.only(left: 8.0),
                            child: Icon(Icons.star_rounded, size: 8, color: Colors.white70),
                          ),
                          Padding(
                            padding: EdgeInsets.only(left: 6.0, top: 8.0),
                            child: Icon(Icons.star_rounded, size: 6, color: Colors.white54),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: const [
                          Padding(
                            padding: EdgeInsets.only(right: 6.0),
                            child: Icon(Icons.cloud_rounded, size: 14, color: Colors.white70),
                          ),
                        ],
                      ),
              ),
            ),

            // Animated Sliding Thumb Knob (Vector Sun / Moon Icon)
            AnimatedAlign(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeInOutCubic,
              alignment: isDarkMode ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: isDarkMode
                        ? const [Color(0xFF818CF8), Color(0xFF4F46E5)] // Moon Gradient
                        : const [Color(0xFFFBBF24), Color(0xFFF59E0B)], // Sun Gradient
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? const Color(0xFF4F46E5).withOpacity(0.6)
                          : const Color(0xFFF59E0B).withOpacity(0.7),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Center(
                  child: Transform.flip(
                    flipX: isDarkMode,
                    child: AnimatedRotation(
                      turns: isDarkMode ? -0.10 : 0.04, // slight tilt
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutBack,
                      child: Icon(
                        isDarkMode ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
