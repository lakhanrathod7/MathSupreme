import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/data/math_tricks_data.dart';
import '../../../../core/models/math_trick.dart';
import '../../../../core/models/trick_progress.dart';
import '../../../../core/providers/trick_progress_provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/theme/app_theme.dart';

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

    // Progress summary stats
    int confidentCount = 0;
    int practisingCount = 0;
    int reviewDueCount = 0;

    for (var t in MathTricksData.tricks) {
      final p = progressMap[t.id];
      if (p != null) {
        final st = p.computedStatus;
        if (st == LearningStatus.confident) confidentCount++;
        if (st == LearningStatus.practising) practisingCount++;
        if (st == LearningStatus.reviewDue) reviewDueCount++;
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: _isSearching
            ? TextField(
                autofocus: true,
                style: TextStyle(color: textThemeColor, fontSize: 15, fontWeight: FontWeight.w600),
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
          const SizedBox(width: 8),
        ],
      ),
      body: MathBackground(
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Learning Progress Summary Bar (3D Neumorphic Card)
                      Neumorphic3DCard(
                        gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                        borderRadius: 22,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: const [
                                    Icon(Icons.insights_rounded, size: 20, color: Colors.white),
                                    SizedBox(width: 8),
                                    Text(
                                      'Learning Progress',
                                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.white),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${confidentCount + practisingCount}/${MathTricksData.tricks.length} Mastered',
                                    style: AppTheme.numericTextStyle.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(child: _buildProgressStat('Confident', '$confidentCount', const Color(0xFF34D399))),
                                Expanded(child: _buildProgressStat('Practising', '$practisingCount', const Color(0xFF60A5FA))),
                                Expanded(child: _buildProgressStat('Review Due', '$reviewDueCount', const Color(0xFFF87171))),
                                Expanded(child: _buildProgressStat('Total Tricks', '${MathTricksData.tricks.length}', const Color(0xFFA78BFA))),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Difficulty Filter Chips Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Techniques (${tricks.length})',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: textThemeColor),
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

              // Techniques List with Rich App 3D Palette Colors!
              tricks.isEmpty
                  ? SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: Center(
                          child: Text(
                            'No technique matched your search.',
                            style: TextStyle(
                              color: isDark ? Colors.white60 : AppColors.secondaryText,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final trick = tricks[index];
                            final progress = progressMap[trick.id] ?? TrickProgress(trickId: trick.id);
                            final status = progress.computedStatus;
                            final cardGradients = AppColors.get3DGradient(index);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Neumorphic3DCard(
                                gradientColors: cardGradients,
                                borderRadius: 22,
                                onTap: () => context.push('/tricks/detail', extra: trick),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.25),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(trick.category.icon, color: Colors.white, size: 20),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  trick.collection.displayName.toUpperCase(),
                                                  style: const TextStyle(
                                                    fontSize: 9.5,
                                                    color: Colors.white70,
                                                    fontWeight: FontWeight.w900,
                                                    letterSpacing: 0.6,
                                                  ),
                                                ),
                                                const SizedBox(height: 1),
                                                Text(
                                                  trick.title,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w900,
                                                    color: Colors.white,
                                                    shadows: [
                                                      Shadow(
                                                        color: Colors.black38,
                                                        offset: Offset(0, 1.5),
                                                        blurRadius: 3,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: Colors.white.withOpacity(0.4), width: 1),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(status.icon, size: 11, color: Colors.white),
                                                const SizedBox(width: 4),
                                                Text(
                                                  status.displayName,
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w900,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        trick.shortDescription,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: Colors.white70,
                                          height: 1.25,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 14),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: Colors.white.withOpacity(0.2),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  trick.difficulty.displayName,
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w900,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                '⏱️ ${trick.estimatedLearningTimeMinutes} min',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.white70,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(12),
                                              boxShadow: const [
                                                BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                                              ],
                                            ),
                                            child: Text(
                                              'Learn ➔',
                                              style: TextStyle(
                                                fontSize: 11.5,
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
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: AppTheme.numericTextStyle.copyWith(fontSize: 17, fontWeight: FontWeight.w900, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.white70, fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _buildMiniDiffChip(String label, bool isSelected, VoidCallback onTap, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 3),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF2563EB) : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isSelected ? const Color(0xFF2563EB) : Colors.transparent),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              color: isSelected ? Colors.white : (isDark ? Colors.white60 : AppColors.secondaryText),
            ),
          ),
        ),
      ),
    );
  }
}
