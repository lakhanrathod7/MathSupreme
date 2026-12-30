import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';

class TablesListScreen extends ConsumerStatefulWidget {
  const TablesListScreen({super.key});

  @override
  ConsumerState<TablesListScreen> createState() => _TablesListScreenState();
}

class _TablesListScreenState extends ConsumerState<TablesListScreen> {
  bool _isSearching = false;
  String _searchQuery = '';
  int _selectedRange = 0; // 0: All, 1+: Dynamic Ranges
  int _maxTableCount = 100; // Unlimited pagination: Starts at 100, grows by +100 infinitely!

  List<(int, int)> _getDynamicRanges(int maxCount) {
    final List<(int, int)> list = [(1, maxCount)];
    const step = 25;
    for (int i = 1; i <= maxCount; i += step) {
      final end = (i + step - 1) > maxCount ? maxCount : (i + step - 1);
      list.add((i, end));
    }
    return list;
  }

  List<int> get _filteredTables {
    final dynamicRanges = _getDynamicRanges(_maxTableCount);
    final selectedRange = (_selectedRange >= 0 && _selectedRange < dynamicRanges.length)
        ? dynamicRanges[_selectedRange]
        : dynamicRanges[0];
    final (minRange, maxRange) = selectedRange;

    final query = _searchQuery.trim();

    var list = List.generate(_maxTableCount, (index) => index + 1)
        .where((n) => n >= minRange && n <= maxRange)
        .toList();

    if (query.isNotEmpty) {
      final queryNum = int.tryParse(query);
      if (queryNum != null) {
        list = list.where((n) => n == queryNum || n.toString().contains(query)).toList();
      } else {
        list = list.where((n) => n.toString().contains(query)).toList();
      }
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final tables = _filteredTables;
    final dynamicRanges = _getDynamicRanges(_maxTableCount);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: _isSearching
            ? TextField(
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: const InputDecoration(
                  counterText: '',
                  hintText: 'Search table (e.g. 7, 24, 150)...',
                  border: InputBorder.none,
                ),
              )
            : Text('Math Tables (1–$_maxTableCount+)'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close_rounded : Icons.search_rounded),
            tooltip: 'Search Table',
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) _searchQuery = '';
              });
            },
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: MathBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 12.h),

              // Filter Chips in 3D Neumorphic Buttons (Dynamic recalculation on unlock)
              SizedBox(
                height: 42.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: dynamicRanges.length,
                  itemBuilder: (context, index) {
                    final (start, end) = dynamicRanges[index];
                    final label = index == 0 ? 'All (1–$_maxTableCount)' : 'Tables $start–$end';
                    return _buildRangeChip(index, label);
                  },
                ),
              ),
              SizedBox(height: 12.h),

              // 3D Neumorphic Color Grid with Load More Button
              Expanded(
                child: tables.isEmpty
                    ? const Center(child: Text('No table found.'))
                    : CustomScrollView(
                        physics: const BouncingScrollPhysics(),
                        slivers: [
                          SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                            sliver: SliverGrid(
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                childAspectRatio: 0.92,
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 12.h,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final number = tables[index];
                                  final cardColor = AppColors.getTable3DColor(number - 1);

                                  return Neumorphic3DCard(
                                    baseColor: cardColor,
                                    borderRadius: 22.r,
                                    onTap: () {
                                      context.push('/tables/detail', extra: number);
                                    },
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            '$number',
                                            style: TextStyle(
                                              fontSize: 32.sp,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.white,
                                              shadows: const [
                                                Shadow(
                                                  color: Colors.black45,
                                                  offset: Offset(0, 2.5),
                                                  blurRadius: 4,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          'Table $number',
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            color: Colors.white.withOpacity(0.95),
                                            fontWeight: FontWeight.w800,
                                            shadows: const [
                                              Shadow(
                                                color: Colors.black38,
                                                offset: Offset(0, 1),
                                                blurRadius: 2,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                childCount: tables.length,
                              ),
                            ),
                          ),

                          // Infinite Load More (+100) Button (Auto-selects "All" range tab)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                              child: Neumorphic3DCard(
                                gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                                borderRadius: 20.r,
                                height: 52.h,
                                onTap: () {
                                  setState(() {
                                    _maxTableCount += 100;
                                    _selectedRange = 0; // Auto switch to "All" range tab so newly added tables appear immediately!
                                  });
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 22.r),
                                    SizedBox(width: 8.w),
                                    Text(
                                      'LOAD MORE TABLES (+100) ➔  [1–${_maxTableCount + 100}]',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12.5.sp,
                                        letterSpacing: 0.6,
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
        ),
      ),
    );
  }

  Widget _buildRangeChip(int index, String label) {
    final isSelected = _selectedRange == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final gradient = isSelected
        ? const [Color(0xFF2563EB), Color(0xFF1D4ED8)]
        : (isDark
            ? const [Color(0xFF334155), Color(0xFF1E293B)]
            : const [Color(0xFFFFFFFF), Color(0xFFE2E8F0)]);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: GestureDetector(
        onTap: () => setState(() => _selectedRange = index),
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
                  : (isDark ? Colors.white12 : Colors.black.withOpacity(0.08)),
              width: 1.2.w,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? const Color(0xFF2563EB).withOpacity(0.35)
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
                Icon(Icons.check_rounded, size: 14.r, color: Colors.white),
                SizedBox(width: 5.w),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w900,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? Colors.white70 : AppColors.darkNavy),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
