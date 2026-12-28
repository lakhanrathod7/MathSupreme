import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Base M Ribbon Letter
  late Animation<double> _mOpacity;
  late Animation<double> _mScale;

  // PNG Character 1: Yellow Sitting Plus (+) -> Top-Right (170, -180) to (42, -64)
  late Animation<Offset> _charPlusPos;
  late Animation<double> _charPlusScale;
  late Animation<double> _charPlusOpacity;

  // PNG Character 2: Red Climbing Multiply (×) -> Bottom-Left (-150, 140) to (6, -20)
  late Animation<Offset> _charMultPos;
  late Animation<double> _charMultScale;
  late Animation<double> _charMultOpacity;

  // PNG Character 3: Purple Waving Square Root (√x) -> Top-Center (14, -200) to (14, -100)
  late Animation<Offset> _charRootPos;
  late Animation<double> _charRootScale;
  late Animation<double> _charRootOpacity;

  // PNG Character 4: Cyan Floating Percent (%) -> Top-Left (-170, -160) to (-64, -75)
  late Animation<Offset> _charPercentPos;
  late Animation<double> _charPercentScale;
  late Animation<double> _charPercentOpacity;

  // PNG Character 5: Green Dancing Divide (÷) -> Far-Left (-200, 14) to (-112, 14)
  late Animation<Offset> _charDividePos;
  late Animation<double> _charDivideScale;
  late Animation<double> _charDivideOpacity;

  // PNG Character 6: Orange Cheering X^2 Box -> Far-Right (200, 32) to (112, 32)
  late Animation<Offset> _charX2Pos;
  late Animation<double> _charX2Scale;
  late Animation<double> _charX2Opacity;

  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    // Optimized snappy 1400ms duration for ultra-fast startup
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // 1. M Ribbon Base Entrance (0ms - 350ms | 0.0 to 0.25)
    _mOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.25, curve: Curves.easeOutCubic),
    );

    _mScale = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.25, curve: Cubic(0.16, 1.0, 0.3, 1.0)),
      ),
    );

    // 2. PNG Character 1: Yellow Sitting Plus (+) (Starts @ 0.18 -> 0.50)
    _charPlusPos = Tween<Offset>(
      begin: const Offset(170, -180),
      end: const Offset(42, -64),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.18, 0.50, curve: Curves.easeOutBack),
      ),
    );
    _charPlusScale = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.18, 0.50, curve: Curves.easeOutBack),
      ),
    );
    _charPlusOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.35, curve: Curves.easeIn),
    );

    // 3. PNG Character 2: Red Climbing Multiply (×) (Starts @ 0.26 -> 0.58)
    _charMultPos = Tween<Offset>(
      begin: const Offset(-150, 140),
      end: const Offset(6, -20),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.26, 0.58, curve: Curves.easeOutBack),
      ),
    );
    _charMultScale = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.26, 0.58, curve: Curves.easeOutBack),
      ),
    );
    _charMultOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.26, 0.42, curve: Curves.easeIn),
    );

    // 4. PNG Character 3: Purple Waving Square Root (√x) (Starts @ 0.34 -> 0.66)
    _charRootPos = Tween<Offset>(
      begin: const Offset(14, -200),
      end: const Offset(14, -100),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.34, 0.66, curve: Curves.easeOutBack),
      ),
    );
    _charRootScale = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.34, 0.66, curve: Curves.easeOutBack),
      ),
    );
    _charRootOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.34, 0.50, curve: Curves.easeIn),
    );

    // 5. PNG Character 4: Cyan Floating Percent (%) (Starts @ 0.42 -> 0.74)
    _charPercentPos = Tween<Offset>(
      begin: const Offset(-170, -160),
      end: const Offset(-64, -75),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.42, 0.74, curve: Curves.easeOutBack),
      ),
    );
    _charPercentScale = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.42, 0.74, curve: Curves.easeOutBack),
      ),
    );
    _charPercentOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.42, 0.58, curve: Curves.easeIn),
    );

    // 6. PNG Character 5: Green Dancing Divide (÷) (Starts @ 0.50 -> 0.82)
    _charDividePos = Tween<Offset>(
      begin: const Offset(-200, 14),
      end: const Offset(-112, 14),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.50, 0.82, curve: Curves.easeOutBack),
      ),
    );
    _charDivideScale = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.50, 0.82, curve: Curves.easeOutBack),
      ),
    );
    _charDivideOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.50, 0.66, curve: Curves.easeIn),
    );

    // 7. PNG Character 6: Orange Cheering X^2 Box (Starts @ 0.58 -> 0.90)
    _charX2Pos = Tween<Offset>(
      begin: const Offset(200, 32),
      end: const Offset(112, 32),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.58, 0.90, curve: Curves.easeOutBack),
      ),
    );
    _charX2Scale = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.58, 0.90, curve: Curves.easeOutBack),
      ),
    );
    _charX2Opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.58, 0.74, curve: Curves.easeIn),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateToHome();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  void _navigateToHome() {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;
    context.go('/home');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlue,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final mOpacity = _mOpacity.value;
          final mScale = _mScale.value;

          return Container(
            width: double.infinity,
            height: double.infinity,
            color: AppColors.primaryBlue,
            child: Center(
              child: SizedBox(
                width: 280,
                height: 280,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // 1. BASE WHITE 'M' RIBBON LOGO
                    if (mOpacity > 0.001)
                      Transform.scale(
                        scale: mScale,
                        child: Opacity(
                          opacity: mOpacity.clamp(0.0, 1.0),
                          child: Image.asset(
                            'assets/images/m_letter.png',
                            width: 210,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                    // 2. PNG CHARACTER 1: Yellow Sitting Plus (+) on Right Crest of M
                    if (_charPlusOpacity.value > 0.001)
                      Transform.translate(
                        offset: _charPlusPos.value,
                        child: Transform.scale(
                          scale: _charPlusScale.value,
                          child: Opacity(
                            opacity: _charPlusOpacity.value.clamp(0.0, 1.0),
                            child: Image.asset(
                              'assets/images/plus_splash.png',
                              width: 58,
                              height: 58,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),

                    // 3. PNG CHARACTER 2: Red Climbing Multiply (×) on Center Dip Slope of M
                    if (_charMultOpacity.value > 0.001)
                      Transform.translate(
                        offset: _charMultPos.value,
                        child: Transform.scale(
                          scale: _charMultScale.value,
                          child: Opacity(
                            opacity: _charMultOpacity.value.clamp(0.0, 1.0),
                            child: Image.asset(
                              'assets/images/multiplay_splash.png',
                              width: 54,
                              height: 54,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),

                    // 4. PNG CHARACTER 3: Purple Waving Square Root (√x) Floating Above Center-Right
                    if (_charRootOpacity.value > 0.001)
                      Transform.translate(
                        offset: _charRootPos.value,
                        child: Transform.scale(
                          scale: _charRootScale.value,
                          child: Opacity(
                            opacity: _charRootOpacity.value.clamp(0.0, 1.0),
                            child: Image.asset(
                              'assets/images/root_splash.png',
                              width: 48,
                              height: 48,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),

                    // 5. PNG CHARACTER 4: Cyan Floating Percent (%) Floating Above Left Crest
                    if (_charPercentOpacity.value > 0.001)
                      Transform.translate(
                        offset: _charPercentPos.value,
                        child: Transform.scale(
                          scale: _charPercentScale.value,
                          child: Opacity(
                            opacity: _charPercentOpacity.value.clamp(0.0, 1.0),
                            child: Image.asset(
                              'assets/images/percentage_splash.png',
                              width: 52,
                              height: 52,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),

                    // 6. PNG CHARACTER 5: Green Dancing Divide (÷) Dancing near Far-Left Leg
                    if (_charDivideOpacity.value > 0.001)
                      Transform.translate(
                        offset: _charDividePos.value,
                        child: Transform.scale(
                          scale: _charDivideScale.value,
                          child: Opacity(
                            opacity: _charDivideOpacity.value.clamp(0.0, 1.0),
                            child: Image.asset(
                              'assets/images/devide_splash.png',
                              width: 50,
                              height: 50,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),

                    // 7. PNG CHARACTER 6: Orange Cheering X^2 Box Cheering near Far-Right Leg
                    if (_charX2Opacity.value > 0.001)
                      Transform.translate(
                        offset: _charX2Pos.value,
                        child: Transform.scale(
                          scale: _charX2Scale.value,
                          child: Opacity(
                            opacity: _charX2Opacity.value.clamp(0.0, 1.0),
                            child: Image.asset(
                              'assets/images/square_splash.png',
                              width: 50,
                              height: 50,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
