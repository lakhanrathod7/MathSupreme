import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/data/math_tricks_data.dart';
import '../../../../core/models/math_trick.dart';
import '../../../../core/providers/trick_progress_provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';

class TricksListScreen extends ConsumerStatefulWidget {
  const TricksListScreen({super.key});

  @override
  ConsumerState<TricksListScreen> createState() => _TricksListScreenState();
}

class _TricksListScreenState extends ConsumerState<TricksListScreen> {
  bool _isSearching = false;
  String _searchQuery = '';

  TrickDifficulty? _selectedDifficulty;

  List<MathTrick> get _filteredTricks {
    return MathTricksData.tricks.where((t) {
      if (_selectedDifficulty != null && t.difficulty != _selectedDifficulty) return false;

      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final matchTitle = t.title.toLowerCase().contains(q);
        final matchDesc = t.shortDescription.toLowerCase().contains(q);
        final matchRule = t.ruleOrShortcut.toLowerCase().contains(q);
        final matchTags = t.searchTags.any((tag) => tag.toLowerCase().contains(q));
        if (!matchTitle && !matchDesc && !matchRule && !matchTags) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final isDark = user.isDarkMode;
    final textThemeColor = isDark ? Colors.white : AppColors.darkNavy;

    final progressMap = ref.watch(trickProgressProvider);
    final tricks = _filteredTricks;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: _isSearching
            ? TextField(
                autofocus: true,
                style: TextStyle(color: textThemeColor, fontSize: 15.sp, fontWeight: FontWeight.w600),
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: const InputDecoration(
                  hintText: 'Search trick, formula, Vedic or Trachtenberg...',
                  border: InputBorder.none,
                ),
              )
            : const Text('Tricks'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close_rounded : Icons.search_rounded),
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
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Difficulty Filter Chips Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Techniques (${tricks.length})',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5.sp, color: textThemeColor),
                          ),
                          Row(
                            children: [
                              _buildMiniDiffChip('All', _selectedDifficulty == null, () => setState(() => _selectedDifficulty = null), isDark),
                              _buildMiniDiffChip('Beg', _selectedDifficulty == TrickDifficulty.beginner, () => setState(() => _selectedDifficulty = TrickDifficulty.beginner), isDark),
                              _buildMiniDiffChip('Int', _selectedDifficulty == TrickDifficulty.intermediate, () => setState(() => _selectedDifficulty = TrickDifficulty.intermediate), isDark),
                              _buildMiniDiffChip('Adv', _selectedDifficulty == TrickDifficulty.advanced, () => setState(() => _selectedDifficulty = TrickDifficulty.advanced), isDark),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Techniques List
              tricks.isEmpty
                  ? SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(30.r),
                        child: Center(
                          child: Text(
                            'No technique matched your search.',
                            style: TextStyle(
                              color: isDark ? Colors.white60 : AppColors.secondaryText,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final trick = tricks[index];
                            final cardGradients = AppColors.get3DGradient(index);

                            return Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: Neumorphic3DCard(
                                gradientColors: cardGradients,
                                borderRadius: 22.r,
                                onTap: () => context.push('/tricks/detail', extra: trick),
                                child: Padding(
                                  padding: EdgeInsets.all(14.r),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(8.r),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.25),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(trick.category.icon, color: Colors.white, size: 20.r),
                                          ),
                                          SizedBox(width: 10.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  trick.collection.displayName.toUpperCase(),
                                                  style: TextStyle(
                                                    fontSize: 9.5.sp,
                                                    color: Colors.white70,
                                                    fontWeight: FontWeight.w900,
                                                    letterSpacing: 0.6,
                                                  ),
                                                ),
                                                SizedBox(height: 1.h),
                                                FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  alignment: Alignment.centerLeft,
                                                  child: Text(
                                                    trick.title,
                                                    style: TextStyle(
                                                      fontSize: 15.sp,
                                                      fontWeight: FontWeight.w900,
                                                      color: Colors.white,
                                                      shadows: const [
                                                        Shadow(
                                                          color: Colors.black38,
                                                          offset: Offset(0, 1.5),
                                                          blurRadius: 3,
                                                        ),
                                                      ],
                                                    ),
                                                    maxLines: 1,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 10.h),
                                      Text(
                                        trick.shortDescription,
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: Colors.white70,
                                          height: 1.25,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 12.h),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                                decoration: BoxDecoration(
                                                  color: Colors.white.withOpacity(0.2),
                                                  borderRadius: BorderRadius.circular(8.r),
                                                ),
                                                child: Text(
                                                  trick.difficulty.displayName,
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    fontWeight: FontWeight.w900,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                              Text(
                                                '⏱️ ${trick.estimatedLearningTimeMinutes} min',
                                                style: TextStyle(
                                                  fontSize: 10.5.sp,
                                                  color: Colors.white70,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(12.r),
                                              boxShadow: const [
                                                BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                                              ],
                                            ),
                                            child: Text(
                                              'Learn ➔',
                                              style: TextStyle(
                                                fontSize: 11.sp,
                                                fontWeight: FontWeight.w900,
                                                color: cardGradients.first,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                          childCount: tricks.length,
                        ),
                      ),
                    ),
              SliverToBoxAdapter(child: SizedBox(height: 40.h)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniDiffChip(String label, bool isSelected, VoidCallback onTap, bool isDark) {
    return Padding(
      padding: EdgeInsets.only(left: 3.w),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF2563EB) : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: isSelected ? const Color(0xFF2563EB) : Colors.transparent),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w900,
              color: isSelected ? Colors.white : (isDark ? Colors.white60 : AppColors.secondaryText),
            ),
          ),
        ),
      ),
    );
  }
}
