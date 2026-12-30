import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';

class SquaresListScreen extends ConsumerStatefulWidget {
  const SquaresListScreen({super.key});

  @override
  ConsumerState<SquaresListScreen> createState() => _SquaresListScreenState();
}

class _SquaresListScreenState extends ConsumerState<SquaresListScreen> {
  bool _isSearching = false;
  String _searchQuery = '';

  int _squaresRange = 0;
  int _rootsRange = 0;
  int _cubesRange = 0;

  int _maxSquaresCount = 100;
  int _maxRootsCount = 100;
  int _maxCubesCount = 100;

  List<(int, int)> _getDynamicRanges(int maxCount) {
    final List<(int, int)> list = [(1, maxCount)];
    const step = 25;
    for (int i = 1; i <= maxCount; i += step) {
      final end = (i + step - 1) > maxCount ? maxCount : (i + step - 1);
      list.add((i, end));
    }
    return list;
  }

  List<int> _filterNumbers(int range, int maxCount) {
    final dynamicRanges = _getDynamicRanges(maxCount);
    final selectedRange = (range >= 0 && range < dynamicRanges.length) ? dynamicRanges[range] : dynamicRanges[0];
    final (minRange, maxRange) = selectedRange;

    // Cap search query string length to 6 digits to prevent OOM/heavy list allocation
    final query = _searchQuery.trim();

    var list = List.generate(maxCount, (index) => index + 1)
        .where((number) => number >= minRange && number <= maxRange)
        .toList();

    if (query.isNotEmpty) {
      list = list.where((number) {
        final sq = number * number;
        final cb = number * number * number;
        return number.toString().contains(query) ||
            sq.toString().contains(query) ||
            cb.toString().contains(query);
      }).toList();
    }

    return list;
  }

  List<int> get _filteredSquares => _filterNumbers(_squaresRange, _maxSquaresCount);

  List<int> get _filteredRoots => _filterNumbers(_rootsRange, _maxRootsCount);

  List<int> get _filteredCubes => _filterNumbers(_cubesRange, _maxCubesCount);

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final isDark = user.isDarkMode;

    final foreground = isDark ? Colors.white : AppColors.darkNavy;
    final background = isDark ? AppColors.darkBackground : AppColors.lightBackground;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: background,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: foreground,
              size: 20.r,
            ),
            onPressed: () => context.pop(),
          ),
          title: _isSearching
              ? TextField(
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'Search number, square or cube...',
                    hintStyle: TextStyle(
                      color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                      fontSize: 13.sp,
                    ),
                    border: InputBorder.none,
                  ),
                )
              : Text(
                  'Squares, Roots & Cubes',
                  style: TextStyle(
                    color: foreground,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
          actions: [
            IconButton(
              tooltip: 'Search',
              onPressed: () {
                setState(() {
                  _isSearching = !_isSearching;
                  if (!_isSearching) _searchQuery = '';
                });
              },
              icon: Icon(
                _isSearching ? Icons.close_rounded : Icons.search_rounded,
                color: foreground,
              ),
            ),
            IconButton(
              tooltip: 'Practice quiz',
              onPressed: () {
                context.push(
                  '/gameplay',
                  extra: {
                    'topic': 'Squares & Roots',
                    'mode': 'practice',
                  },
                );
              },
              icon: Image.asset(
                'assets/gaming_controller.gif',
                width: 26.r,
                height: 26.r,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.sports_esports_rounded,
                  color: foreground,
                ),
              ),
            ),
            SizedBox(width: 4.w),
          ],
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(56.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Container(
                height: 46.h,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardSurface : const Color(0xFFEEF0F7),
                  borderRadius: BorderRadius.circular(15.r),
                ),
                child: TabBar(
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: isDark ? const Color(0xFF34415B) : Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(
                          isDark ? 0.12 : 0.06,
                        ),
                        blurRadius: 5.r,
                        offset: Offset(0, 2.h),
                      ),
                    ],
                  ),
                  labelColor: isDark ? Colors.white : AppColors.primaryBlue,
                  unselectedLabelColor: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                  labelStyle: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                  ),
                  tabs: [
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'x²',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          const Text('Squares'),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '√x',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          const Text('Roots'),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'x³',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          const Text('Cubes'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: MathBackground(
          child: TabBarView(
            children: [
              _buildSquaresTab(context, isDark),
              _buildRootsTab(context, isDark),
              _buildCubesTab(context, isDark),
            ],
          ),
        ),
      ),
    );
  }

  // SQUARES TAB

  Widget _buildSquaresTab(BuildContext context, bool isDark) {
    final numbers = _filteredSquares;

    return SafeArea(
      child: Column(
        children: [
          SizedBox(height: 12.h),
          _buildRangeFilters(
            selectedRange: _squaresRange,
            maxCount: _maxSquaresCount,
            accentColor: const Color(0xFF7041D9),
            isDark: isDark,
            onSelected: (index) {
              setState(() => _squaresRange = index);
            },
          ),
          SizedBox(height: 12.h),
          Expanded(
            child: numbers.isEmpty
                ? _buildEmptyState(isDark)
                : CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 12.h),
                        sliver: SliverGrid(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 2.1,
                            crossAxisSpacing: 10.w,
                            mainAxisSpacing: 12.h,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final number = numbers[index];
                              final square = number * number;
                              final cardColor = AppColors.getTable3DColor(number - 1);

                              return _buildNumberCard(
                                baseColor: cardColor,
                                equation: '$number² = $square',
                              );
                            },
                            childCount: numbers.length,
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                          child: Neumorphic3DCard(
                            gradientColors: const [Color(0xFF7041D9), Color(0xFF5B21B6)],
                            borderRadius: 18.r,
                            height: 48.h,
                            onTap: () {
                              setState(() {
                                _maxSquaresCount += 100;
                                _squaresRange = 0; // Automatically switch to "All" range to display newly loaded items
                              });
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 20.r),
                                SizedBox(width: 8.w),
                                Text(
                                  'LOAD MORE SQUARES (+100) ➔  [1–${_maxSquaresCount + 100}]',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12.sp,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // SQUARE ROOTS TAB

  Widget _buildRootsTab(BuildContext context, bool isDark) {
    final numbers = _filteredRoots;

    return SafeArea(
      child: Column(
        children: [
          SizedBox(height: 12.h),
          _buildRangeFilters(
            selectedRange: _rootsRange,
            maxCount: _maxRootsCount,
            accentColor: const Color(0xFF0891B2),
            isDark: isDark,
            onSelected: (index) {
              setState(() => _rootsRange = index);
            },
          ),
          SizedBox(height: 12.h),
          Expanded(
            child: numbers.isEmpty
                ? _buildEmptyState(isDark)
                : CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 12.h),
                        sliver: SliverGrid(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 2.1,
                            crossAxisSpacing: 10.w,
                            mainAxisSpacing: 12.h,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final number = numbers[index];
                              final square = number * number;
                              final cardColor = AppColors.getTable3DColor(number - 1);

                              return _buildNumberCard(
                                baseColor: cardColor,
                                equation: '√$square = $number',
                              );
                            },
                            childCount: numbers.length,
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                          child: Neumorphic3DCard(
                            gradientColors: const [Color(0xFF0891B2), Color(0xFF0E7490)],
                            borderRadius: 18.r,
                            height: 48.h,
                            onTap: () {
                              setState(() {
                                _maxRootsCount += 100;
                                _rootsRange = 0; // Automatically switch to "All" range to display newly loaded items
                              });
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 20.r),
                                SizedBox(width: 8.w),
                                Text(
                                  'LOAD MORE ROOTS (+100) ➔  [1–${_maxRootsCount + 100}]',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12.sp,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // CUBES TAB (x³)

  Widget _buildCubesTab(BuildContext context, bool isDark) {
    final numbers = _filteredCubes;

    return SafeArea(
      child: Column(
        children: [
          SizedBox(height: 12.h),
          _buildRangeFilters(
            selectedRange: _cubesRange,
            maxCount: _maxCubesCount,
            accentColor: const Color(0xFFD97706),
            isDark: isDark,
            onSelected: (index) {
              setState(() => _cubesRange = index);
            },
          ),
          SizedBox(height: 12.h),
          Expanded(
            child: numbers.isEmpty
                ? _buildEmptyState(isDark)
                : CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 12.h),
                        sliver: SliverGrid(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 2.1,
                            crossAxisSpacing: 10.w,
                            mainAxisSpacing: 12.h,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final number = numbers[index];
                              final cube = number * number * number;
                              final cardColor = AppColors.getTable3DColor(number - 1);

                              return _buildNumberCard(
                                baseColor: cardColor,
                                equation: '$number³ = $cube',
                              );
                            },
                            childCount: numbers.length,
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                          child: Neumorphic3DCard(
                            gradientColors: const [Color(0xFFD97706), Color(0xFFB45309)],
                            borderRadius: 18.r,
                            height: 48.h,
                            onTap: () {
                              setState(() {
                                _maxCubesCount += 100;
                                _cubesRange = 0; // Automatically switch to "All" range to display newly loaded items
                              });
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 20.r),
                                SizedBox(width: 8.w),
                                Text(
                                  'LOAD MORE CUBES (+100) ➔  [1–${_maxCubesCount + 100}]',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12.sp,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // REUSABLE 3D NUMBER CARD WITH PURE WHITE HIGH-CONTRAST TEXT

  Widget _buildNumberCard({
    required Color baseColor,
    required String equation,
  }) {
    return Neumorphic3DCard(
      baseColor: baseColor,
      borderRadius: 18.r,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            equation,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.1,
              shadows: const [
                Shadow(
                  color: Colors.black54,
                  offset: Offset(0, 1.5),
                  blurRadius: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // RANGE FILTERS WITH DYNAMIC RANGE GENERATION & SELECTED UNLOCK HIGHLIGHT

  Widget _buildRangeFilters({
    required int selectedRange,
    required int maxCount,
    required Color accentColor,
    required bool isDark,
    required ValueChanged<int> onSelected,
  }) {
    final ranges = _getDynamicRanges(maxCount);

    return SizedBox(
      height: 40.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: ranges.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final isSelected = selectedRange == index;
          final (start, end) = ranges[index];
          final label = index == 0 ? 'All (1–$maxCount)' : '$start–$end';

          final gradient = isSelected
              ? [accentColor, Color.lerp(accentColor, Colors.black, 0.2)!]
              : (isDark
                  ? const [Color(0xFF334155), Color(0xFF1E293B)]
                  : const [Color(0xFFFFFFFF), Color(0xFFE2E8F0)]);

          return GestureDetector(
            onTap: () => onSelected(index),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: isSelected
                      ? Colors.white.withOpacity(0.5)
                      : (isDark ? Colors.white12 : Colors.black12),
                  width: 1.2.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? accentColor.withOpacity(0.35)
                        : Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                    blurRadius: 6.r,
                    offset: Offset(0, 3.h),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected) ...[
                    Icon(
                      Icons.check_rounded,
                      size: 14.r,
                      color: Colors.white,
                    ),
                    SizedBox(width: 5.w),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w900,
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Colors.white70 : AppColors.darkNavy),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // EMPTY STATE

  Widget _buildEmptyState(bool isDark) {
    final secondaryColor = isDark
        ? AppColors.darkSecondaryText
        : AppColors.secondaryText;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCardSurface : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 38.r,
                color: secondaryColor,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'No matching numbers found',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : AppColors.darkNavy,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Try another number or range.',
              style: TextStyle(
                fontSize: 12.sp,
                color: secondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
