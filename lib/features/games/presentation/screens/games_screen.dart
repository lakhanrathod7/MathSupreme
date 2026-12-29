import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/data/math_games_data.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import 'game_setup_dialog.dart';

class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key});

  void _openGameSetup(BuildContext context, MathGameItem game) {
    showDialog(
      context: context,
      builder: (context) => GameSetupDialog(game: game),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Games Library'),
      ),
      body: MathBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Premium 3D Games Header Banner
              Neumorphic3DCard(
                gradientColors: const [Color(0xFF2563EB), Color(0xFF9333EA)],
                borderRadius: 22.r,
                margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                padding: EdgeInsets.all(16.r),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.r),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.sports_esports_rounded, color: Colors.white, size: 28.r),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '10 Interactive Math Games',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 15.sp,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Choose difficulty, question count & play!',
                            style: TextStyle(color: Colors.white70, fontSize: 11.sp, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 3D Mini-Games Grid
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.all(16.r),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.88,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                  ),
                  itemCount: MathGamesData.games.length,
                  itemBuilder: (context, index) {
                    final game = MathGamesData.games[index];
                    final gradientColors = AppColors.get3DGradient(index);

                    return Neumorphic3DCard(
                      gradientColors: gradientColors,
                      borderRadius: 22.r,
                      onTap: () => _openGameSetup(context, game),
                      child: Padding(
                        padding: EdgeInsets.all(12.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8.r),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.25),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(game.icon, color: Colors.white, size: 28.r),
                                ),
                              ],
                            ),
                            const Spacer(),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                game.title,
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  shadows: const [
                                    Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                                  ],
                                ),
                                maxLines: 1,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              game.description,
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: Colors.white70,
                                height: 1.2,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Spacer(),

                            // Play Button Row
                            Center(
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 5.h),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12.r),
                                  boxShadow: const [
                                    BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                                  ],
                                ),
                                child: Text(
                                  'Play ➔',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w900,
                                    color: gradientColors.first,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
