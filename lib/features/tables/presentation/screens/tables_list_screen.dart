import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/shared_widgets/sky_scene_theme_toggle.dart';

class TablesListScreen extends ConsumerStatefulWidget {
  const TablesListScreen({super.key});

  @override
  ConsumerState<TablesListScreen> createState() => _TablesListScreenState();
}

class _TablesListScreenState extends ConsumerState<TablesListScreen> {
  bool _isSearching = false;
  String _searchQuery = '';
  int _selectedRange = 0; // 0: All, 1: 1-10, 2: 11-20, 3: 21-50, 4: 51-100+
  int _maxTableCount = 100; // Unlimited pagination: Starts at 100, grows by +100 infinitely!

  List<int> get _filteredTables {
    int maxLimit = _maxTableCount;

    if (_searchQuery.trim().isNotEmpty) {
      final queryNum = int.tryParse(_searchQuery.trim());
      if (queryNum != null && queryNum > maxLimit) {
        maxLimit = queryNum + 20; // Auto-expand if searching beyond current limit
      }
    }

    List<int> list = List.generate(maxLimit, (index) => index + 1);

    if (_selectedRange == 1) list = list.where((n) => n >= 1 && n <= 10).toList();
    if (_selectedRange == 2) list = list.where((n) => n >= 11 && n <= 20).toList();
    if (_selectedRange == 3) list = list.where((n) => n >= 21 && n <= 50).toList();
    if (_selectedRange == 4) list = list.where((n) => n >= 51 && n <= 100).toList();

    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.trim();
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
    final user = ref.watch(userProvider);
    final notifier = ref.read(userProvider.notifier);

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
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: const InputDecoration(
                  hintText: 'Search table (e.g. 7, 24, 150)...',
                  border: InputBorder.none,
                ),
              )
            : Text('Math Tables'),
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
          const SizedBox(width: 8),
        ],
      ),
      body: MathBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // Filter Chips
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _buildRangeChip(0, 'All (1–$_maxTableCount)'),
                    _buildRangeChip(1, 'Tables 1–10'),
                    _buildRangeChip(2, 'Tables 11–20'),
                    _buildRangeChip(3, 'Tables 21–50'),
                    _buildRangeChip(4, 'Tables 51–100'),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 3D Neumorphic Color Grid with Load More Button
              Expanded(
                child: tables.isEmpty
                    ? const Center(child: Text('No table found.'))
                    : CustomScrollView(
                        physics: const BouncingScrollPhysics(),
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            sliver: SliverGrid(
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                childAspectRatio: 0.92,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final number = tables[index];
                                  final cardColor = AppColors.getTable3DColor(number - 1);

                                  return Neumorphic3DCard(
                                    baseColor: cardColor,
                                    borderRadius: 22,
                                    onTap: () {
                                      context.push('/tables/detail', extra: number);
                                    },
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '$number',
                                          style: const TextStyle(
                                            fontSize: 34,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            shadows: [
                                              Shadow(
                                                color: Colors.black45,
                                                offset: Offset(0, 2.5),
                                                blurRadius: 4,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Table $number',
                                          style: TextStyle(
                                            fontSize: 11.5,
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

                          // Infinite Load More (+100) Button
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                              child: Neumorphic3DCard(
                                gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                                borderRadius: 20,
                                height: 52,
                                onTap: () {
                                  setState(() {
                                    _maxTableCount += 100;
                                  });
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 22),
                                    const SizedBox(width: 8),
                                    Text(
                                      'LOAD MORE TABLES (+100) ➔  [1–${_maxTableCount + 100}]',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        selected: isSelected,
        label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        selectedColor: AppColors.primaryBlue,
        labelStyle: TextStyle(color: isSelected ? Colors.white : null),
        onSelected: (_) => setState(() => _selectedRange = index),
      ),
    );
  }
}
